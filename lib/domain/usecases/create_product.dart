import '../entities/product.dart';
import '../entities/product_payload.dart';
import '../repositories/product_repository.dart';

class CreateProduct {
  const CreateProduct(this._repository);

  final ProductRepository _repository;

  Future<Product> call(ProductPayload payload) {
    return _repository.createProduct(payload);
  }
}
