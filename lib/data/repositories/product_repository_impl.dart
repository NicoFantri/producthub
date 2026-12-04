import '../../domain/entities/category_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/entities/product_payload.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<ProductPage> getProducts({int limit = 10, int skip = 0}) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    int limit = 10,
    int skip = 0,
  }) {
    return _remoteDataSource.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
    );
  }

  @override
  Future<ProductPage> getProductsByCategory({
    required String category,
    int limit = 10,
    int skip = 0,
  }) {
    return _remoteDataSource.getProductsByCategory(
      category: category,
      limit: limit,
      skip: skip,
    );
  }

  @override
  Future<List<CategoryItem>> getCategories() {
    return _remoteDataSource.getCategories();
  }

  @override
  Future<Product> getProductDetail(int id) {
    return _remoteDataSource.getProductDetail(id);
  }

  @override
  Future<Product> createProduct(ProductPayload payload) async {
    final created = await _remoteDataSource.createProduct(payload);
    final trimmedThumb = payload.thumbnail.trim();
    return created.copyWith(
      title: created.title.isNotEmpty ? created.title : payload.title.trim(),
      description: created.description.isNotEmpty
          ? created.description
          : payload.description.trim(),
      category: created.category.isNotEmpty
          ? created.category
          : payload.category.trim(),
      thumbnail: trimmedThumb.isNotEmpty ? trimmedThumb : created.thumbnail,
      images: trimmedThumb.isNotEmpty ? [trimmedThumb] : created.images,
      stock: created.stock > 0 ? created.stock : 1,
      availabilityStatus: created.availabilityStatus ?? 'In Stock',
      isLocalOnly: true,
    );
  }

  @override
  Future<Product> updateProduct({
    required int id,
    required ProductPayload payload,
    Product? existingProduct,
  }) async {
    final isLocalOnly = existingProduct?.isLocalOnly ?? false;
    final remoteUpdated = await _remoteDataSource.updateProduct(
      id: id,
      payload: payload,
      isLocalOnly: isLocalOnly,
    );

    final trimmedThumb = payload.thumbnail.trim();
    final updatedImages = <String>[
      if (trimmedThumb.isNotEmpty) trimmedThumb,
      if (existingProduct != null)
        ...existingProduct.images.where((url) => url != trimmedThumb),
    ];

    if (existingProduct == null) {
      return remoteUpdated.copyWith(
        thumbnail: trimmedThumb,
        images: trimmedThumb.isNotEmpty ? [trimmedThumb] : remoteUpdated.images,
      );
    }

    return existingProduct.copyWith(
      title: payload.title.trim(),
      description: payload.description.trim(),
      category: payload.category.trim(),
      price: payload.price,
      thumbnail: trimmedThumb,
      images: updatedImages.isNotEmpty ? updatedImages : remoteUpdated.images,
      discountPercentage: !isLocalOnly && remoteUpdated.discountPercentage > 0
          ? remoteUpdated.discountPercentage
          : existingProduct.discountPercentage,
      rating: !isLocalOnly && remoteUpdated.rating > 0
          ? remoteUpdated.rating
          : existingProduct.rating,
      stock: !isLocalOnly && remoteUpdated.stock > 0
          ? remoteUpdated.stock
          : existingProduct.stock,
      brand: remoteUpdated.brand ?? existingProduct.brand,
      isLocalOnly: isLocalOnly,
    );
  }

  @override
  Future<void> deleteProduct({
    required int id,
    bool isLocalOnly = false,
  }) {
    return _remoteDataSource.deleteProduct(id: id, isLocalOnly: isLocalOnly);
  }
}
