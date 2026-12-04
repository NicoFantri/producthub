import '../entities/product.dart';
import '../entities/product_payload.dart';
import '../repositories/product_repository.dart';

class UpdateProduct {
  const UpdateProduct(this._repository);

  final ProductRepository _repository;

  Future<Product> call({
    required int id,
    required ProductPayload payload,
    Product? existingProduct,
  }) {
    return _repository.updateProduct(
      id: id,
      payload: payload,
      existingProduct: existingProduct,
    );
  }
}
