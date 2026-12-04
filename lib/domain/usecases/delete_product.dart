import '../repositories/product_repository.dart';

class DeleteProduct {
  const DeleteProduct(this._repository);

  final ProductRepository _repository;

  Future<void> call({
    required int id,
    bool isLocalOnly = false,
  }) {
    return _repository.deleteProduct(id: id, isLocalOnly: isLocalOnly);
  }
}
