import '../../core/constants/api_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/product_payload.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

abstract interface class ProductRemoteDataSource {
  Future<ProductPageModel> getProducts({int limit = 10, int skip = 0});

  Future<ProductPageModel> searchProducts({
    required String query,
    int limit = 10,
    int skip = 0,
  });

  Future<ProductPageModel> getProductsByCategory({
    required String category,
    int limit = 10,
    int skip = 0,
  });

  Future<List<CategoryModel>> getCategories();

  Future<ProductModel> getProductDetail(int id);

  Future<ProductModel> createProduct(ProductPayload payload);

  Future<ProductModel> updateProduct({
    required int id,
    required ProductPayload payload,
    bool isLocalOnly = false,
  });

  Future<void> deleteProduct({
    required int id,
    bool isLocalOnly = false,
  });
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<ProductPageModel> getProducts({int limit = 10, int skip = 0}) {
    return _fetchPage(ApiConstants.productsUri(limit: limit, skip: skip));
  }

  @override
  Future<ProductPageModel> searchProducts({
    required String query,
    int limit = 10,
    int skip = 0,
  }) {
    return _fetchPage(
      ApiConstants.searchProductsUri(query: query, limit: limit, skip: skip),
    );
  }

  @override
  Future<ProductPageModel> getProductsByCategory({
    required String category,
    int limit = 10,
    int skip = 0,
  }) {
    return _fetchPage(
      ApiConstants.productsByCategoryUri(
        category: category,
        limit: limit,
        skip: skip,
      ),
    );
  }

  Future<ProductPageModel> _fetchPage(Uri uri) async {
    final response = await _apiClient.get(uri);
    if (response is! Map<String, dynamic>) {
      throw const ParseException('Expected a JSON object for products page.');
    }
    return ProductPageModel.fromJson(response);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _apiClient.get(ApiConstants.categoriesUri());
    if (response is! List) {
      throw const ParseException('Expected a JSON list for categories.');
    }
    return response
        .map(CategoryModel.fromDynamic)
        .where((category) => category.slug.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<ProductModel> getProductDetail(int id) async {
    final response = await _apiClient.get(ApiConstants.productDetailUri(id));
    if (response is! Map<String, dynamic>) {
      throw const ParseException('Expected a JSON object for product detail.');
    }
    return ProductModel.fromJson(response);
  }

  @override
  Future<ProductModel> createProduct(ProductPayload payload) async {
    final response = await _apiClient.post(
      ApiConstants.addProductUri(),
      body: payload.toJson(),
    );
    if (response is! Map<String, dynamic>) {
      throw const ParseException('Expected a JSON object for created product.');
    }
    return ProductModel.fromJson(response, isLocalOnly: true);
  }

  @override
  Future<ProductModel> updateProduct({
    required int id,
    required ProductPayload payload,
    bool isLocalOnly = false,
  }) async {
    try {
      final response = await _apiClient.put(
        ApiConstants.productDetailUri(id),
        body: payload.toJson(),
      );
      if (response is! Map<String, dynamic>) {
        throw const ParseException(
          'Expected a JSON object for updated product.',
        );
      }
      return ProductModel.fromJson(response, isLocalOnly: isLocalOnly);
    } on NotFoundException {
      // DummyJSON simulates POST /products/add without persisting IDs on the server,
      // so PUT /products/{id} for a session-created product returns 404.
      if (isLocalOnly) {
        return ProductModel(
          id: id,
          title: payload.title.trim(),
          description: payload.description.trim(),
          category: payload.category.trim(),
          price: payload.price,
          discountPercentage: 0,
          rating: 0,
          stock: 0,
          thumbnail: payload.thumbnail.trim(),
          images: [payload.thumbnail.trim()],
          availabilityStatus: 'In Stock',
          isLocalOnly: true,
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteProduct({
    required int id,
    bool isLocalOnly = false,
  }) async {
    try {
      await _apiClient.delete(ApiConstants.productDetailUri(id));
    } on NotFoundException {
      if (!isLocalOnly) rethrow;
    }
  }
}
