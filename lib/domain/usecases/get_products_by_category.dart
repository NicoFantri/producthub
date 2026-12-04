import '../entities/product_page.dart';
import '../repositories/product_repository.dart';

class GetProductsByCategory {
  const GetProductsByCategory(this._repository);

  final ProductRepository _repository;

  Future<ProductPage> call({
    required String category,
    int limit = 10,
    int skip = 0,
  }) {
    return _repository.getProductsByCategory(
      category: category,
      limit: limit,
      skip: skip,
    );
  }
}
