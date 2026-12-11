jest.mock('../src/config/prisma', () => ({
  product: {
    updateMany: jest.fn(),
    findMany: jest.fn(),
    create: jest.fn(),
  },
}));

const prisma = require('../src/config/prisma');
const ProductModel = require('../src/models/ProductModel');

describe('ProductModel.update', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    prisma.product.updateMany.mockResolvedValue({ count: 1 });
  });

  it('converts empty category_id and collection_id to null (multipart forms send empty strings)', async () => {
    await ProductModel.update('product-1', {
      name: 'Vestido',
      category_id: '',
      collection_id: '',
    });

    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { name: 'Vestido', category_id: null, collection_id: null },
    });
  });

  it('keeps valid relation ids untouched', async () => {
    await ProductModel.update('product-1', {
      category_id: 'cat-1',
      collection_id: 'col-1',
    });

    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { category_id: 'cat-1', collection_id: 'col-1' },
    });
  });

  it('parses is_featured string flags correctly', async () => {
    await ProductModel.update('product-1', { is_featured: '0' });
    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { is_featured: false },
    });

    await ProductModel.update('product-1', { is_featured: '1' });
    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { is_featured: true },
    });
  });

  it('returns false when there is nothing to update', async () => {
    const result = await ProductModel.update('product-1', {});

    expect(result).toBe(false);
    expect(prisma.product.updateMany).not.toHaveBeenCalled();
  });

  it('converts empty gender string to null (multipart forms send empty strings)', async () => {
    await ProductModel.update('product-1', { gender: '' });

    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { gender: null },
    });
  });

  it('keeps a valid gender value untouched', async () => {
    await ProductModel.update('product-1', { gender: 'female' });

    expect(prisma.product.updateMany).toHaveBeenCalledWith({
      where: { id: 'product-1' },
      data: { gender: 'female' },
    });
  });
});

describe('ProductModel.findAll', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    prisma.product.findMany.mockResolvedValue([]);
  });

  it('applies the gender filter when provided', async () => {
    await ProductModel.findAll({ gender: 'male' });

    expect(prisma.product.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ gender: 'male' }),
      }),
    );
  });

  it('ignores an empty gender filter', async () => {
    await ProductModel.findAll({ gender: '' });

    const [call] = prisma.product.findMany.mock.calls[0];
    expect(call.where).not.toHaveProperty('gender');
  });

  it('excludes discarded products when no status filter is provided', async () => {
    await ProductModel.findAll();

    const [call] = prisma.product.findMany.mock.calls[0];
    expect(call.where.status).toEqual({ not: 'discarded' });
  });

  it('returns discarded products when the status filter is explicit', async () => {
    await ProductModel.findAll({ status: 'discarded' });

    const [call] = prisma.product.findMany.mock.calls[0];
    expect(call.where.status).toBe('discarded');
  });
});

describe('ProductModel.create', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    prisma.product.create.mockResolvedValue({ id: 'product-1' });
  });

  it('persists the gender when provided', async () => {
    await ProductModel.create({
      store_id: 'store-1',
      code: 'V001',
      name: 'Vestido',
      gender: 'female',
    });

    expect(prisma.product.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ gender: 'female' }),
    });
  });

  it('defaults gender to null when not provided', async () => {
    await ProductModel.create({
      store_id: 'store-1',
      code: 'V001',
      name: 'Vestido',
    });

    expect(prisma.product.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ gender: null }),
    });
  });
});
