abstract final class ApiConstants {
  static const String baseUrl = 'https://dummyjson.com';
  static const int defaultLimit = 10;
  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration searchDebounceDuration = Duration(milliseconds: 450);

  static Uri productsUri({int limit = defaultLimit, int skip = 0}) {
    return Uri.parse('$baseUrl/products').replace(
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
      },
    );
  }

  static Uri productDetailUri(int id) => Uri.parse('$baseUrl/products/$id');

  static Uri searchProductsUri({
    required String query,
    int limit = defaultLimit,
    int skip = 0,
  }) {
    return Uri.parse('$baseUrl/products/search').replace(
      queryParameters: {
        'q': query,
        'limit': '$limit',
        'skip': '$skip',
      },
    );
  }

  static Uri categoriesUri() => Uri.parse('$baseUrl/products/categories');

  static Uri productsByCategoryUri({
    required String category,
    int limit = defaultLimit,
    int skip = 0,
  }) {
    final encodedCategory = Uri.encodeComponent(category);
    return Uri.parse('$baseUrl/products/category/$encodedCategory').replace(
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
      },
    );
  }

  static Uri addProductUri() => Uri.parse('$baseUrl/products/add');
}
