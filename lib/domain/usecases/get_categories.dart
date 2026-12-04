import '../entities/category_item.dart';
import '../repositories/product_repository.dart';

class GetCategories {
  const GetCategories(this._repository);

  final ProductRepository _repository;

  Future<List<CategoryItem>> call() {
    return _repository.getCategories();
  }
}
