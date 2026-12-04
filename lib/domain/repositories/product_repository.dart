import '../entities/category_item.dart';
import '../entities/product.dart';
import '../entities/product_page.dart';
import '../entities/product_payload.dart';

abstract interface class ProductRepository {
  Future<ProductPage> getProducts({int limit = 10, int skip = 0});

  Future<ProductPage> searchProducts({
    required String query,
    int limit = 10,
    int skip = 0,
  });

  Future<ProductPage> getProductsByCategory({
    required String category,
    int limit = 10,
    int skip = 0,
  });

  Future<List<CategoryItem>> getCategories();

  Future<Product> getProductDetail(int id);

  Future<Product> createProduct(ProductPayload payload);

  Future<Product> updateProduct({
    required int id,
    required ProductPayload payload,
    Product? existingProduct,
  });

  Future<void> deleteProduct({
    required int id,
    bool isLocalOnly = false,
  });
}
