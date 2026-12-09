jest.mock('../src/config/prisma', () => ({
  product: {
    updateMany: jest.fn(),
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
});
