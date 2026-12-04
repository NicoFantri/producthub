import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_hub/core/errors/app_exception.dart';
import 'package:product_hub/domain/entities/category_item.dart';
import 'package:product_hub/domain/entities/product.dart';
import 'package:product_hub/domain/entities/product_page.dart';
import 'package:product_hub/domain/entities/product_payload.dart';
import 'package:product_hub/domain/repositories/product_repository.dart';
import 'package:product_hub/presentation/providers/product_provider.dart';

class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository({this.totalItems = 5, this.pageSize = 2}) {
    _catalog = List.generate(
      totalItems,
      (index) => Product(
        id: index + 1,
        title: 'Product ${index + 1}',
        description: 'Description for product ${index + 1}',
        category: index.isEven ? 'beauty' : 'laptops',
        price: 10.0 + index,
        discountPercentage: 10.0,
        rating: 4.5,
        stock: 20 + index,
        brand: 'Brand ${index + 1}',
        thumbnail: 'https://example.com/${index + 1}.png',
        images: ['https://example.com/${index + 1}.png'],
      ),
    );
  }

  final int totalItems;
  final int pageSize;
  late final List<Product> _catalog;

  bool failNextFetch = false;
  bool failPagination = false;
  Completer<ProductPage>? searchCompleter;
  int getProductsCalls = 0;

  @override
  Future<ProductPage> getProducts({int limit = 10, int skip = 0}) async {
    getProductsCalls++;
    if (failNextFetch) {
      failNextFetch = false;
      throw const NetworkException('Offline');
    }
    if (skip > 0 && failPagination) {
      failPagination = false;
      throw const NetworkException('Pagination failed');
    }
    final slice = _catalog.skip(skip).take(limit).toList();
    return ProductPage(
      products: slice,
      total: _catalog.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    int limit = 10,
    int skip = 0,
  }) async {
    if (searchCompleter != null && query == 'slow') {
      return searchCompleter!.future;
    }
    final matches = _catalog
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ProductPage(
      products: matches.skip(skip).take(limit).toList(),
      total: matches.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<ProductPage> getProductsByCategory({
    required String category,
    int limit = 10,
    int skip = 0,
  }) async {
    final matches = _catalog.where((p) => p.category == category).toList();
    return ProductPage(
      products: matches.skip(skip).take(limit).toList(),
      total: matches.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<List<CategoryItem>> getCategories() async {
    return const [
      CategoryItem(slug: 'beauty', name: 'Beauty'),
      CategoryItem(slug: 'laptops', name: 'Laptops'),
    ];
  }

  @override
  Future<Product> getProductDetail(int id) async {
    return _catalog.firstWhere((p) => p.id == id);
  }

  @override
  Future<Product> createProduct(ProductPayload payload) async {
    return Product(
      id: 195,
      title: payload.title,
      description: payload.description,
      category: payload.category,
      price: payload.price,
      discountPercentage: 0,
      rating: 0,
      stock: 1,
      thumbnail: payload.thumbnail,
      images: [payload.thumbnail],
      isLocalOnly: true,
    );
  }

  @override
  Future<Product> updateProduct({
    required int id,
    required ProductPayload payload,
    Product? existingProduct,
  }) async {
    final base = existingProduct ?? _catalog.firstWhere((p) => p.id == id);
    return base.copyWith(
      title: payload.title,
      description: payload.description,
      price: payload.price,
      category: payload.category,
      thumbnail: payload.thumbnail,
    );
  }

  @override
  Future<void> deleteProduct({
    required int id,
    bool isLocalOnly = false,
  }) async {}
}

void main() {
  group('ProductProvider', () {
    test('initializes products, categories, and paginates without duplicates', () async {
      final repo = _FakeProductRepository(totalItems: 5, pageSize: 2);
      final provider = ProductProvider.fromRepository(repo, pageSize: 2);

      await provider.initialize();
      expect(provider.products.length, 2);
      expect(provider.totalCount, 5);
      expect(provider.categories.length, 2);
      expect(provider.hasMore, isTrue);

      await provider.loadMoreProducts();
      expect(provider.products.length, 4);
      expect(provider.products.map((p) => p.id).toSet().length, 4);

      await provider.loadMoreProducts();
      expect(provider.products.length, 5);
      expect(provider.hasMore, isFalse);

      final callsBeforeExtraLoad = repo.getProductsCalls;
      await provider.loadMoreProducts();
      expect(repo.getProductsCalls, callsBeforeExtraLoad);
    });

    test('retains existing items on pagination error and recovers on retry', () async {
      final repo = _FakeProductRepository(totalItems: 4, pageSize: 2);
      final provider = ProductProvider.fromRepository(repo, pageSize: 2);

      await provider.initialize();
      repo.failPagination = true;
      await provider.loadMoreProducts();

      expect(provider.products.length, 2);
      expect(provider.paginationErrorMessage, isNotNull);

      await provider.loadMoreProducts();
      expect(provider.products.length, 4);
      expect(provider.paginationErrorMessage, isNull);
    });

    test('prevents stale search results from overwriting newer search', () async {
      final repo = _FakeProductRepository(totalItems: 5, pageSize: 10);
      final completer = Completer<ProductPage>();
      repo.searchCompleter = completer;

      final provider = ProductProvider.fromRepository(repo, pageSize: 10);
      await provider.initialize();

      final slowFuture = provider.searchProducts('slow');
      await provider.searchProducts('Product 3');

      expect(provider.products.length, 1);
      expect(provider.products.single.title, 'Product 3');

      completer.complete(
        ProductPage(
          products: [
            const Product(
              id: 999,
              title: 'Stale Result',
              description: 'Old',
              category: 'beauty',
              price: 1,
              discountPercentage: 0,
              rating: 1,
              stock: 1,
              thumbnail: '',
              images: [],
            ),
          ],
          total: 1,
          skip: 0,
          limit: 10,
        ),
      );
      await slowFuture;

      expect(provider.products.length, 1);
      expect(provider.products.single.title, 'Product 3');
    });

    test('keeps existing list when pull-to-refresh fails', () async {
      final repo = _FakeProductRepository(totalItems: 3, pageSize: 10);
      final provider = ProductProvider.fromRepository(repo, pageSize: 10);
      await provider.initialize();

      repo.failNextFetch = true;
      final refreshResult = await provider.refreshProducts();

      expect(refreshResult.isSuccess, isFalse);
      expect(provider.products.length, 3);
      expect(provider.errorMessage, isNull);
    });

    test('synchronizes create, update, and delete across refresh and detail', () async {
      final repo = _FakeProductRepository(totalItems: 3, pageSize: 10);
      final provider = ProductProvider.fromRepository(repo, pageSize: 10);
      await provider.initialize();

      final firstCreate = await provider.createProduct(
        const ProductPayload(
          title: 'Created One',
          description: 'First created product',
          price: 55.0,
          category: 'beauty',
          thumbnail: 'https://example.com/c1.png',
        ),
      );
      final secondCreate = await provider.createProduct(
        const ProductPayload(
          title: 'Created Two',
          description: 'Second created product',
          price: 65.0,
          category: 'beauty',
          thumbnail: 'https://example.com/c2.png',
        ),
      );

      expect(firstCreate.isSuccess, isTrue);
      expect(secondCreate.isSuccess, isTrue);
      expect(firstCreate.data!.id, isNot(secondCreate.data!.id));
      expect(provider.totalCount, 5);

      await provider.updateProduct(
        id: 1,
        payload: const ProductPayload(
          title: 'Product 1 Edited',
          description: 'Edited description',
          price: 99.0,
          category: 'beauty',
          thumbnail: 'https://example.com/edited.png',
        ),
      );

      await provider.deleteProduct(2);
      expect(provider.totalCount, 4);

      await provider.refreshProducts();
      expect(provider.products.any((p) => p.id == 2), isFalse);
      expect(
        provider.products.firstWhere((p) => p.id == 1).title,
        'Product 1 Edited',
      );
      expect(provider.products.any((p) => p.title == 'Created One'), isTrue);
      expect(provider.products.any((p) => p.title == 'Created Two'), isTrue);

      await provider.loadProductDetail(1);
      expect(provider.selectedProduct?.title, 'Product 1 Edited');

      // Local created product matches DummyJSON search rules (description + hyphen normalization)
      await provider.searchProducts('First-created');
      expect(provider.products.any((p) => p.title == 'Created One'), isTrue);
    });

    test('manages favorites, cart items, and featured offers cleanly', () async {
      final repo = _FakeProductRepository(totalItems: 5, pageSize: 10);
      final provider = ProductProvider.fromRepository(repo, pageSize: 10);
      await provider.initialize();

      final product = provider.products.first;
      expect(provider.featuredOffers, isNotEmpty);

      provider.toggleFavorite(product.id);
      expect(provider.isFavorite(product.id), isTrue);
      expect(provider.favoriteCount, 1);
      expect(provider.favoriteProducts.single.id, product.id);

      provider.addToCart(product, quantity: 2);
      expect(provider.totalCartCount, 2);
      expect(provider.cartTotalPrice, closeTo(product.price * 2, 0.001));

      provider.updateCartQuantity(product.id, 3);
      expect(provider.totalCartCount, 3);

      // Deleting a product removes it from favorites and cart too
      await provider.deleteProduct(product.id);
      expect(provider.isFavorite(product.id), isFalse);
      expect(provider.totalCartCount, 0);
    });

    test('manages register, login validation, and logout session profile', () {
      final repo = _FakeProductRepository(totalItems: 2, pageSize: 10);
      final provider = ProductProvider.fromRepository(repo, pageSize: 10);

      expect(provider.isSignedIn, isFalse);

      final reg = provider.registerAccount(
        name: 'Alex Morgan',
        email: 'Alex@example.com',
        password: 'secret123',
      );
      expect(reg.isSuccess, isTrue);
      expect(provider.currentUser?.name, 'Alex Morgan');
      expect(provider.currentUser?.initials, 'AM');

      provider.logoutAccount();
      expect(provider.isSignedIn, isFalse);

      final wrongPass = provider.loginAccount(
        email: 'alex@example.com',
        password: 'wrong',
      );
      expect(wrongPass.isSuccess, isFalse);

      final okLogin = provider.loginAccount(
        email: 'alex@example.com',
        password: 'secret123',
      );
      expect(okLogin.isSuccess, isTrue);
      expect(provider.currentUser?.name, 'Alex Morgan');
    });
  });
}
