const request = require('supertest');
const app = require('../src/app');
const CollectionModel = require('../src/models/CollectionModel');
const ProductModel = require('../src/models/ProductModel');

// --- MOCKS ---

// 1. Mock do Banco de Dados (Model)
jest.mock('../src/models/ProductModel');
jest.mock('../src/models/CollectionModel');

// 2. Mock da Autenticação (Simula usuário logado)
let mockRole = 'attendant';
jest.mock('../src/middlewares/authMiddleware', () => ({
  protect: (req, res, next) => {
    // Simulando um usuário da Loja A (role mutável por teste)
    req.user = { id: 'user-1', role: mockRole, storeId: 'store-A' };
    next();
  },
  protectAllowingPasswordChange: (req, res, next) => next(),
  restrictTo:
    (..._roles) =>
    (req, res, next) =>
      next(),
}));

// 3. Mock do Upload de Imagens (NOVO e IMPORTANTE)
// Isso impede que o teste tente usar o S3/R2 ou Sharp de verdade
jest.mock('../src/middlewares/imageMiddleware', () => ({
  // Simula o Multer (passa direto)
  uploadArray: (req, res, next) => next(),

  // Simula o processamento do Sharp/R2
  optimizeAndUploadImages: (req, res, next) => {
    // Injetamos imagens falsas como se o upload tivesse funcionado
    req.processedImages = [
      { id: 'img-1', url_thumb: 'thumb.webp', url_full: 'full.webp', is_main: true },
    ];
    next();
  },
}));

describe('Product API (CRUD & Global Search)', () => {
  // Limpa os mocks antes de cada teste para não haver contagem de chamadas errada
  beforeEach(() => {
    mockRole = 'attendant';
    jest.clearAllMocks();
  });

  // --- TESTE DE CRIAÇÃO ---
  it('POST /api/products › Should create product and associate images', async () => {
    const newProductPayload = {
      name: 'Vestido Gala Vermelho',
      code: 'VEST-RED-01',
      rental_price: 250.0,
      store_id: 'store-A',
      is_featured: true,
    };

    // Configura o retorno do Mock do Model
    ProductModel.create.mockResolvedValue('new-product-uuid-123'); // Agora retorna apenas o ID
    ProductModel.addImages.mockResolvedValue(); // Simula sucesso ao salvar imagens

    const res = await request(app).post('/api/products').send(newProductPayload);

    // Verificações
    expect(res.statusCode).toBe(201);
    expect(res.body.productId).toBe('new-product-uuid-123');

    // Verifica se o Model.create foi chamado corretamente com is_featured convertido
    expect(ProductModel.create).toHaveBeenCalledWith(
      expect.objectContaining({
        name: 'Vestido Gala Vermelho',
        is_featured: 1, // O controller converte true -> 1
      }),
    );

    // Verifica se o Model.addImages foi chamado (pois nosso mock de middleware injetou imagens)
    expect(ProductModel.addImages).toHaveBeenCalledWith(
      'new-product-uuid-123',
      expect.any(Array), // Espera um array de imagens
    );
  });

  // --- TESTE DE BUSCA POR ID (Com Imagens) ---
  it('GET /api/products/:id › Should return product data WITH images', async () => {
    const mockProduct = { id: 'prod-1', name: 'Terno Azul', store_id: 'store-A' };
    const mockImages = [{ url_thumb: 't.webp', is_main: 1 }];

    ProductModel.findById.mockResolvedValue(mockProduct);
    ProductModel.getImagesByProductId.mockResolvedValue(mockImages);

    const res = await request(app).get('/api/products/prod-1');

    expect(res.statusCode).toBe(200);
    // Verifica se a resposta mesclou o produto com o array de imagens
    expect(res.body.data.name).toBe('Terno Azul');
    expect(res.body.data.images).toHaveLength(1);
    expect(res.body.data.images[0].url_thumb).toBe('t.webp');
  });

  // --- TESTE DE BUSCA PADRÃO (Filtro Loja) ---
  it('GET /api/products › Should filter by user storeId by default', async () => {
    ProductModel.findAll.mockResolvedValue([]);

    await request(app).get('/api/products');

    expect(ProductModel.findAll).toHaveBeenCalledWith(
      expect.objectContaining({ store_id: 'store-A' }),
    );
  });

  // --- TESTE DE BUSCA GLOBAL ---
  it('GET /api/products?global_search=true › Should IGNORE store filter for admin', async () => {
    mockRole = 'admin';
    ProductModel.findAll.mockResolvedValue([]);

    await request(app).get('/api/products?global_search=true');

    const calls = ProductModel.findAll.mock.calls[0][0];

    expect(calls.store_id).toBeUndefined();
  });

  it('GET /api/products?global_search=true › Should keep store filter for local_manager', async () => {
    mockRole = 'local_manager';
    ProductModel.findAll.mockResolvedValue([]);

    await request(app).get('/api/products?global_search=true');

    const calls = ProductModel.findAll.mock.calls[0][0];

    expect(calls.store_id).toBe('store-A');
  });
});

describe('PUT /api/products/:id › collection handling', () => {
  const mockProduct = { id: 'prod-1', name: 'Terno Azul', store_id: 'store-A' };

  beforeEach(() => {
    jest.clearAllMocks();
    ProductModel.findById.mockResolvedValue(mockProduct);
    ProductModel.update.mockResolvedValue(true);
  });

  it('accepts an empty collection_id ("") and lets the model normalize it to null', async () => {
    const res = await request(app).put('/api/products/prod-1').send({ collection_id: '' });

    expect(res.statusCode).toBe(200);
    // An empty string is not a lookup: the collection check must be skipped
    expect(CollectionModel.findById).not.toHaveBeenCalled();
    expect(ProductModel.update).toHaveBeenCalledWith(
      'prod-1',
      expect.objectContaining({ collection_id: '' }),
    );
  });

  it('accepts a valid collection belonging to the product store', async () => {
    CollectionModel.findById.mockResolvedValue({ id: 'col-1', store_id: 'store-A' });

    const res = await request(app).put('/api/products/prod-1').send({ collection_id: 'col-1' });

    expect(res.statusCode).toBe(200);
    expect(CollectionModel.findById).toHaveBeenCalledWith('col-1');
    expect(ProductModel.update).toHaveBeenCalledWith(
      'prod-1',
      expect.objectContaining({ collection_id: 'col-1' }),
    );
  });

  it('rejects an unknown collection_id with 400 instead of a Prisma P2003 500', async () => {
    CollectionModel.findById.mockResolvedValue(null);

    const res = await request(app)
      .put('/api/products/prod-1')
      .send({ collection_id: 'col-unknown' });

    expect(res.statusCode).toBe(400);
    expect(res.body.message).toBe('Coleção não encontrada para esta loja.');
    expect(ProductModel.update).not.toHaveBeenCalled();
  });

  it('rejects a collection from another store with 400', async () => {
    CollectionModel.findById.mockResolvedValue({ id: 'col-2', store_id: 'store-B' });

    const res = await request(app).put('/api/products/prod-1').send({ collection_id: 'col-2' });

    expect(res.statusCode).toBe(400);
    expect(res.body.message).toBe('Coleção não encontrada para esta loja.');
    expect(ProductModel.update).not.toHaveBeenCalled();
  });
});

describe('PUT /api/products/:id › status handling', () => {
  const mockProduct = { id: 'prod-1', name: 'Terno Azul', store_id: 'store-A', status: 'reserved' };

  beforeEach(() => {
    jest.clearAllMocks();
    ProductModel.findById.mockResolvedValue(mockProduct);
    ProductModel.update.mockResolvedValue(true);
  });

  it('allows editing other fields while keeping the current managed status', async () => {
    const res = await request(app)
      .put('/api/products/prod-1')
      .send({ name: 'Terno Azul Editado', status: 'reserved' });

    expect(res.statusCode).toBe(200);
    expect(ProductModel.update).toHaveBeenCalledWith(
      'prod-1',
      expect.objectContaining({ name: 'Terno Azul Editado' }),
    );
  });

  it('rejects changing the status to a managed (stock-affecting) status', async () => {
    const res = await request(app).put('/api/products/prod-1').send({ status: 'rented' });

    expect(res.statusCode).toBe(400);
    expect(res.body.message).toBe('Status de produto inválido.');
    expect(ProductModel.update).not.toHaveBeenCalled();
  });

  it('accepts changing the status to a settable status', async () => {
    const res = await request(app).put('/api/products/prod-1').send({ status: 'available' });

    expect(res.statusCode).toBe(200);
    expect(ProductModel.update).toHaveBeenCalledWith(
      'prod-1',
      expect.objectContaining({ status: 'available' }),
    );
  });
});

describe('POST /api/products › collection handling', () => {
  const basePayload = {
    name: 'Vestido Gala Azul',
    code: 'VEST-BLUE-01',
    rental_price: 300.0,
  };

  beforeEach(() => {
    jest.clearAllMocks();
    ProductModel.create.mockResolvedValue('new-product-uuid-456');
    ProductModel.addImages.mockResolvedValue();
  });

  it('accepts a valid collection belonging to the user store', async () => {
    CollectionModel.findById.mockResolvedValue({ id: 'col-1', store_id: 'store-A' });

    const res = await request(app)
      .post('/api/products')
      .send({ ...basePayload, collection_id: 'col-1' });

    expect(res.statusCode).toBe(201);
    expect(CollectionModel.findById).toHaveBeenCalledWith('col-1');
    expect(ProductModel.create).toHaveBeenCalledWith(
      expect.objectContaining({ collection_id: 'col-1' }),
    );
  });

  it('rejects an unknown collection_id with 400 instead of a Prisma P2003 500', async () => {
    CollectionModel.findById.mockResolvedValue(null);

    const res = await request(app)
      .post('/api/products')
      .send({ ...basePayload, collection_id: 'col-unknown' });

    expect(res.statusCode).toBe(400);
    expect(res.body.message).toBe('Coleção não encontrada para esta loja.');
    expect(ProductModel.create).not.toHaveBeenCalled();
  });

  it('rejects a collection from another store with 400', async () => {
    CollectionModel.findById.mockResolvedValue({ id: 'col-2', store_id: 'store-B' });

    const res = await request(app)
      .post('/api/products')
      .send({ ...basePayload, collection_id: 'col-2' });

    expect(res.statusCode).toBe(400);
    expect(res.body.message).toBe('Coleção não encontrada para esta loja.');
    expect(ProductModel.create).not.toHaveBeenCalled();
  });
});
