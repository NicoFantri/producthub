import '../entities/product_page.dart';
import '../repositories/product_repository.dart';

class SearchProducts {
  const SearchProducts(this._repository);

  final ProductRepository _repository;

  Future<ProductPage> call({
    required String query,
    int limit = 10,
    int skip = 0,
  }) {
    return _repository.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
    );
  }
}
