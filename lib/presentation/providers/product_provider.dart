import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/constants/api_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/entities/category_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/entities/product_payload.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/create_product.dart';
import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/get_products_by_category.dart';
import '../../domain/usecases/search_products.dart';
import '../../domain/usecases/update_product.dart';

class UserSessionProfile {
  const UserSessionProfile({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PH';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class ActionResult<T> {
  const ActionResult.success({this.data, this.message}) : isSuccess = true;
  const ActionResult.failure(this.message) : isSuccess = false, data = null;

  final bool isSuccess;
  final T? data;
  final String? message;
}

class ProductProvider extends ChangeNotifier {
  ProductProvider({
    required GetProducts getProducts,
    required SearchProducts searchProducts,
    required GetProductsByCategory getProductsByCategory,
    required GetCategories getCategories,
    required GetProductDetail getProductDetail,
    required CreateProduct createProduct,
    required UpdateProduct updateProduct,
    required DeleteProduct deleteProduct,
    this.pageSize = ApiConstants.defaultLimit,
  }) : _getProducts = getProducts,
       _searchProducts = searchProducts,
       _getProductsByCategory = getProductsByCategory,
       _getCategories = getCategories,
       _getProductDetail = getProductDetail,
       _createProduct = createProduct,
       _updateProduct = updateProduct,
       _deleteProduct = deleteProduct;

  factory ProductProvider.fromRepository(
    ProductRepository repository, {
    int pageSize = ApiConstants.defaultLimit,
  }) {
    return ProductProvider(
      getProducts: GetProducts(repository),
      searchProducts: SearchProducts(repository),
      getProductsByCategory: GetProductsByCategory(repository),
      getCategories: GetCategories(repository),
      getProductDetail: GetProductDetail(repository),
      createProduct: CreateProduct(repository),
      updateProduct: UpdateProduct(repository),
      deleteProduct: DeleteProduct(repository),
      pageSize: pageSize,
    );
  }

  final GetProducts _getProducts;
  final SearchProducts _searchProducts;
  final GetProductsByCategory _getProductsByCategory;
  final GetCategories _getCategories;
  final GetProductDetail _getProductDetail;
  final CreateProduct _createProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;
  final int pageSize;

  final List<Product> _products = [];
  final List<CategoryItem> _categories = [];

  // In-memory session synchronization registries because DummyJSON simulates CRUD.
  final List<Product> _createdProducts = [];
  final Map<int, Product> _updatedProducts = {};
  final Map<int, Product> _deletedServerProducts = {};
  final Map<int, Product> _knownProductsById = {};
  final Map<String, String> _categoryThumbnails = {};
  final Set<int> _favoriteIds = {};
  final Map<int, int> _cartQuantities = {};
  final Map<String, ({String name, String password})> _registeredAccounts = {};

  UserSessionProfile? _currentUser;

  Product? _selectedProduct;
  String _searchQuery = '';
  String? _selectedCategory;

  int _serverTotal = 0;
  int _nextServerSkip = 0;
  int _activeQueryId = 0;
  int _nextLocalProductId = 195;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSearching = false;
  bool _isSubmitting = false;
  bool _isDetailLoading = false;
  bool _isCategoriesLoading = false;
  bool _isRefreshing = false;
  bool _initialized = false;
  bool _disposed = false;

  String? _errorMessage;
  String? _paginationErrorMessage;
  String? _detailErrorMessage;

  List<Product> get products => List<Product>.unmodifiable(_products);
  List<CategoryItem> get categories =>
      List<CategoryItem>.unmodifiable(_categories);

  Product? get selectedProduct => _selectedProduct;
  UserSessionProfile? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSearching => _isSearching;
  bool get isSubmitting => _isSubmitting;
  bool get isDetailLoading => _isDetailLoading;
  bool get isCategoriesLoading => _isCategoriesLoading;
  bool get isRefreshing => _isRefreshing;

  String? get errorMessage => _errorMessage;
  String? get paginationErrorMessage => _paginationErrorMessage;
  String? get detailErrorMessage => _detailErrorMessage;

  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty || _selectedCategory != null;

  bool get hasMore => _nextServerSkip < _serverTotal;

  int get favoriteCount => _favoriteIds.length;
  bool isFavorite(int id) => _favoriteIds.contains(id);
  List<Product> get favoriteProducts => _favoriteIds
      .map((id) => _knownProductsById[id])
      .whereType<Product>()
      .toList(growable: false);

  int get totalCartCount =>
      _cartQuantities.values.fold(0, (sum, qty) => sum + qty);

  double get cartTotalPrice {
    var total = 0.0;
    for (final entry in _cartQuantities.entries) {
      final product = _knownProductsById[entry.key];
      if (product != null) {
        total += product.price * entry.value;
      }
    }
    return total;
  }

  List<({Product product, int quantity})> get cartItems {
    final items = <({Product product, int quantity})>[];
    for (final entry in _cartQuantities.entries) {
      final product = _knownProductsById[entry.key];
      if (product != null && entry.value > 0) {
        items.add((product: product, quantity: entry.value));
      }
    }
    return items;
  }

  List<Product> get featuredOffers {
    final source = _knownProductsById.values
        .where((p) => !_deletedServerProducts.containsKey(p.id))
        .toList();
    source.sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
    return source.take(4).toList(growable: false);
  }

  String? categoryThumbnail(String slug) =>
      _categoryThumbnails[slug.toLowerCase()];

  void toggleFavorite(int id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    _notifySafely();
  }

  void addToCart(Product product, {int quantity = 1}) {
    if (quantity <= 0) return;
    _cacheProduct(product);
    _cartQuantities[product.id] = (_cartQuantities[product.id] ?? 0) + quantity;
    _notifySafely();
  }

  void updateCartQuantity(int id, int quantity) {
    if (quantity <= 0) {
      _cartQuantities.remove(id);
    } else if (_cartQuantities.containsKey(id)) {
      _cartQuantities[id] = quantity;
    }
    _notifySafely();
  }

  void removeFromCart(int id) {
    if (_cartQuantities.remove(id) != null) {
      _notifySafely();
    }
  }

  void clearCart() {
    if (_cartQuantities.isEmpty) return;
    _cartQuantities.clear();
    _notifySafely();
  }

  ActionResult<UserSessionProfile> registerAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    _registeredAccounts[cleanEmail] = (name: cleanName, password: password);
    _currentUser = UserSessionProfile(name: cleanName, email: cleanEmail);
    _notifySafely();
    return ActionResult.success(
      data: _currentUser,
      message: 'Welcome, $cleanName! Account created for this session.',
    );
  }

  ActionResult<UserSessionProfile> loginAccount({
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final existing = _registeredAccounts[cleanEmail];
    if (existing != null) {
      if (existing.password != password) {
        return const ActionResult.failure('Incorrect password for this email.');
      }
      _currentUser = UserSessionProfile(
        name: existing.name,
        email: cleanEmail,
      );
    } else {
      final rawPrefix = cleanEmail.split('@').first;
      final derivedName = rawPrefix.isNotEmpty
          ? '${rawPrefix[0].toUpperCase()}${rawPrefix.substring(1)}'
          : 'Member';
      _currentUser = UserSessionProfile(name: derivedName, email: cleanEmail);
    }
    _notifySafely();
    return ActionResult.success(
      data: _currentUser,
      message: 'Signed in as ${_currentUser!.name}.',
    );
  }

  void logoutAccount() {
    if (_currentUser == null) return;
    _currentUser = null;
    _notifySafely();
  }

  int get totalCount {
    final createdCount = _matchingCreatedProducts().length;
    final deletedCount = _matchingDeletedServerCount();
    final adjusted = _serverTotal + createdCount - deletedCount;
    return math.max(_products.length, adjusted);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await Future.wait([
      loadCategories(),
      _loadFirstPage(showFullLoading: true),
    ]);
  }

  Future<void> loadCategories() async {
    if (_isCategoriesLoading) return;
    _isCategoriesLoading = true;
    _notifySafely();

    try {
      final result = await _getCategories();
      if (_disposed) return;
      _categories
        ..clear()
        ..addAll(result);
    } catch (_) {
      // Categories enhance filtering and forms; products remain usable even if categories fail.
    } finally {
      _isCategoriesLoading = false;
      _notifySafely();
    }
  }

  Future<void> retryProducts() async {
    if (_categories.isEmpty) {
      await Future.wait([
        loadCategories(),
        _loadFirstPage(showFullLoading: true),
      ]);
    } else {
      await _loadFirstPage(showFullLoading: true);
    }
  }

  Future<ActionResult<void>> refreshProducts() async {
    if (_isRefreshing) {
      return const ActionResult.success();
    }
    _isRefreshing = true;
    final requestId = ++_activeQueryId;
    final keepExistingVisible = _products.isNotEmpty;

    if (!keepExistingVisible) {
      _isLoading = true;
      _errorMessage = null;
      _notifySafely();
    }

    try {
      final page = await _fetchPageByCurrentFilter(skip: 0);
      if (_disposed || requestId != _activeQueryId) {
        return const ActionResult.success();
      }
      _applyFirstPageResult(page);
      if (_categories.isEmpty) {
        loadCategories();
      }
      return const ActionResult.success(message: 'Catalog updated.');
    } catch (error) {
      if (_disposed || requestId != _activeQueryId) {
        return const ActionResult.success();
      }
      final message = _toUserMessage(error);
      if (!keepExistingVisible) {
        _errorMessage = message;
      }
      return ActionResult.failure(message);
    } finally {
      _isRefreshing = false;
      if (requestId == _activeQueryId) {
        _isLoading = false;
        _isSearching = false;
      }
      _notifySafely();
    }
  }

  Future<void> searchProducts(String query) async {
    final normalized = query.trim();
    if (normalized == _searchQuery && _errorMessage == null) return;

    _searchQuery = normalized;
    if (normalized.isNotEmpty) {
      _selectedCategory = null;
    }

    await _loadFirstPage(
      showFullLoading: true,
      markSearching: normalized.isNotEmpty,
    );
  }

  Future<void> clearSearch() async {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    await _loadFirstPage(showFullLoading: true);
  }

  Future<void> selectCategory(String? categorySlug) async {
    final normalized = (categorySlug == null || categorySlug.trim().isEmpty)
        ? null
        : categorySlug.trim();
    if (normalized == _selectedCategory && _searchQuery.isEmpty) return;

    _selectedCategory = normalized;
    _searchQuery = '';
    await _loadFirstPage(showFullLoading: true);
  }

  Future<void> resetFilters() async {
    if (!hasActiveFilters && _errorMessage == null) return;
    _searchQuery = '';
    _selectedCategory = null;
    await _loadFirstPage(showFullLoading: true);
  }

  Future<void> loadMoreProducts() async {
    if (_isLoading || _isLoadingMore || _isRefreshing || !hasMore) return;

    final requestId = _activeQueryId;
    _isLoadingMore = true;
    _paginationErrorMessage = null;
    _notifySafely();

    try {
      final page = await _fetchPageByCurrentFilter(skip: _nextServerSkip);
      if (_disposed || requestId != _activeQueryId) return;

      _nextServerSkip = page.skip + page.products.length;
      _serverTotal = page.total;

      final existingIds = _products.map((p) => p.id).toSet();
      final nextItems = _applySessionSyncToServerItems(page.products)
          .where((item) => existingIds.add(item.id))
          .toList(growable: false);
      _cacheProducts(nextItems);
      _products.addAll(nextItems);
    } catch (error) {
      if (_disposed || requestId != _activeQueryId) return;
      _paginationErrorMessage = _toUserMessage(error);
    } finally {
      _isLoadingMore = false;
      _notifySafely();
    }
  }

  Future<void> loadProductDetail(int id, {Product? initialProduct}) async {
    final localProduct = _findKnownProduct(id) ?? initialProduct;
    if (localProduct != null && localProduct.isLocalOnly) {
      _selectedProduct = _updatedProducts[id] ?? localProduct;
      _detailErrorMessage = null;
      _isDetailLoading = false;
      _notifySafely();
      return;
    }

    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedProduct = null;
    _notifySafely();

    try {
      final fetched = await _getProductDetail(id);
      if (_disposed) return;

      if (_deletedServerProducts.containsKey(id)) {
        _detailErrorMessage = 'This product has been deleted.';
        _selectedProduct = null;
      } else {
        final synced = _updatedProducts[id] ?? fetched;
        _cacheProduct(synced);
        _selectedProduct = synced;
        _replaceProductInList(synced);
      }
    } catch (error) {
      if (_disposed) return;
      _detailErrorMessage = _toUserMessage(error);
    } finally {
      _isDetailLoading = false;
      _notifySafely();
    }
  }

  Future<ActionResult<Product>> createProduct(ProductPayload payload) async {
    if (_isSubmitting) {
      return const ActionResult.failure('Another operation is in progress.');
    }

    _isSubmitting = true;
    _notifySafely();

    try {
      final created = await _createProduct(payload);
      if (_disposed) {
        return const ActionResult.failure('Operation cancelled.');
      }

      final assignedId = _allocateSessionProductId(created.id);
      final syncedProduct = created.copyWith(id: assignedId, isLocalOnly: true);

      _createdProducts.insert(0, syncedProduct);
      _cacheProduct(syncedProduct);
      if (_matchesCurrentFilter(syncedProduct)) {
        _products.insert(0, syncedProduct);
      }

      return ActionResult.success(
        data: syncedProduct,
        message: 'Product "${syncedProduct.title}" added successfully.',
      );
    } catch (error) {
      return ActionResult.failure(_toUserMessage(error));
    } finally {
      _isSubmitting = false;
      _notifySafely();
    }
  }

  Future<ActionResult<Product>> updateProduct({
    required int id,
    required ProductPayload payload,
    Product? fallbackProduct,
  }) async {
    if (_isSubmitting) {
      return const ActionResult.failure('Another operation is in progress.');
    }

    _isSubmitting = true;
    _notifySafely();

    try {
      final existing = _findKnownProduct(id) ?? fallbackProduct;
      final updated = await _updateProduct(
        id: id,
        payload: payload,
        existingProduct: existing,
      );
      if (_disposed) {
        return const ActionResult.failure('Operation cancelled.');
      }

      _updatedProducts[id] = updated;
      _cacheProduct(updated);

      final createdIndex = _createdProducts.indexWhere((p) => p.id == id);
      if (createdIndex != -1) {
        _createdProducts[createdIndex] = updated;
      }

      if (_matchesCurrentFilter(updated)) {
        final replaced = _replaceProductInList(updated);
        if (!replaced && _errorMessage == null) {
          _products.insert(0, updated);
        }
      } else {
        _products.removeWhere((p) => p.id == id);
      }

      if (_selectedProduct?.id == id) {
        _selectedProduct = updated;
      }

      return ActionResult.success(
        data: updated,
        message: 'Product "${updated.title}" updated successfully.',
      );
    } catch (error) {
      return ActionResult.failure(_toUserMessage(error));
    } finally {
      _isSubmitting = false;
      _notifySafely();
    }
  }

  Future<ActionResult<void>> deleteProduct(
    int id, {
    Product? fallbackProduct,
  }) async {
    if (_isSubmitting) {
      return const ActionResult.failure('Another operation is in progress.');
    }

    _isSubmitting = true;
    _notifySafely();

    try {
      final existing = _findKnownProduct(id) ?? fallbackProduct;
      final isLocalOnly = existing?.isLocalOnly ?? false;

      await _deleteProduct(id: id, isLocalOnly: isLocalOnly);
      if (_disposed) {
        return const ActionResult.failure('Operation cancelled.');
      }

      if (isLocalOnly) {
        _createdProducts.removeWhere((p) => p.id == id);
      } else if (existing != null) {
        _deletedServerProducts[id] = existing;
      } else {
        _deletedServerProducts[id] = Product(
          id: id,
          title: '',
          description: '',
          category: '',
          price: 0,
          discountPercentage: 0,
          rating: 0,
          stock: 0,
          thumbnail: '',
          images: const [],
        );
      }

      _updatedProducts.remove(id);
      _knownProductsById.remove(id);
      _favoriteIds.remove(id);
      _cartQuantities.remove(id);
      _products.removeWhere((p) => p.id == id);

      if (_selectedProduct?.id == id) {
        _selectedProduct = null;
      }

      return const ActionResult.success(
        message: 'Product deleted from catalog.',
      );
    } catch (error) {
      return ActionResult.failure(_toUserMessage(error));
    } finally {
      _isSubmitting = false;
      _notifySafely();
    }
  }

  Future<void> _loadFirstPage({
    required bool showFullLoading,
    bool markSearching = false,
  }) async {
    final requestId = ++_activeQueryId;

    if (showFullLoading) {
      _isLoading = true;
    }
    _isSearching = markSearching;
    _isLoadingMore = false;
    _errorMessage = null;
    _paginationErrorMessage = null;
    _notifySafely();

    try {
      final page = await _fetchPageByCurrentFilter(skip: 0);
      if (_disposed || requestId != _activeQueryId) return;
      _applyFirstPageResult(page);
    } catch (error) {
      if (_disposed || requestId != _activeQueryId) return;
      _products.clear();
      _serverTotal = 0;
      _nextServerSkip = 0;
      _errorMessage = _toUserMessage(error);
    } finally {
      if (requestId == _activeQueryId) {
        _isLoading = false;
        _isSearching = false;
        _notifySafely();
      }
    }
  }

  Future<ProductPage> _fetchPageByCurrentFilter({required int skip}) {
    if (_searchQuery.isNotEmpty) {
      return _searchProducts(
        query: _searchQuery,
        limit: pageSize,
        skip: skip,
      );
    }
    if (_selectedCategory != null) {
      return _getProductsByCategory(
        category: _selectedCategory!,
        limit: pageSize,
        skip: skip,
      );
    }
    return _getProducts(limit: pageSize, skip: skip);
  }

  void _applyFirstPageResult(ProductPage page) {
    _errorMessage = null;
    _paginationErrorMessage = null;
    _serverTotal = page.total;
    _nextServerSkip = page.skip + page.products.length;

    final seenIds = <int>{};
    final synced = <Product>[];

    for (final created in _matchingCreatedProducts()) {
      if (seenIds.add(created.id)) {
        synced.add(created);
      }
    }

    for (final item in _applySessionSyncToServerItems(page.products)) {
      if (seenIds.add(item.id)) {
        synced.add(item);
      }
    }

    _cacheProducts(synced);
    _products
      ..clear()
      ..addAll(synced);
  }

  void _cacheProducts(Iterable<Product> items) {
    for (final item in items) {
      _cacheProduct(item);
    }
  }

  void _cacheProduct(Product item) {
    _knownProductsById[item.id] = item;
    final thumb = item.primaryImage;
    if (thumb.isNotEmpty) {
      _categoryThumbnails.putIfAbsent(item.category.toLowerCase(), () => thumb);
    }
  }

  Iterable<Product> _applySessionSyncToServerItems(List<Product> serverItems) {
    return serverItems
        .where((item) => !_deletedServerProducts.containsKey(item.id))
        .map((item) => _updatedProducts[item.id] ?? item);
  }

  List<Product> _matchingCreatedProducts() {
    return _createdProducts
        .where(_matchesCurrentFilter)
        .toList(growable: false);
  }

  int _matchingDeletedServerCount() {
    if (_deletedServerProducts.isEmpty) return 0;
    return _deletedServerProducts.values
        .where((item) => !item.isLocalOnly && _matchesCurrentFilter(item))
        .length;
  }

  bool _matchesCurrentFilter(Product product) {
    if (_searchQuery.isNotEmpty) {
      final needle = _searchQuery.trim().toLowerCase().replaceAll('-', ' ');
      return product.title.toLowerCase().contains(needle) ||
          product.description.toLowerCase().contains(needle);
    }
    if (_selectedCategory != null) {
      return product.category.toLowerCase() == _selectedCategory!.toLowerCase();
    }
    return true;
  }

  int _allocateSessionProductId(int suggestedId) {
    final existingIds = <int>{
      ..._products.map((p) => p.id),
      ..._createdProducts.map((p) => p.id),
      ..._updatedProducts.keys,
      ..._deletedServerProducts.keys,
    };

    if (suggestedId > 0 && !existingIds.contains(suggestedId)) {
      _nextLocalProductId = math.max(_nextLocalProductId, suggestedId + 1);
      return suggestedId;
    }

    while (existingIds.contains(_nextLocalProductId)) {
      _nextLocalProductId++;
    }
    return _nextLocalProductId++;
  }

  Product? _findKnownProduct(int id) {
    if (_selectedProduct?.id == id) return _selectedProduct;
    for (final item in _products) {
      if (item.id == id) return item;
    }
    for (final item in _createdProducts) {
      if (item.id == id) return item;
    }
    return _updatedProducts[id];
  }

  bool _replaceProductInList(Product updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index == -1) return false;
    _products[index] = updated;
    return true;
  }

  String _toUserMessage(Object error) {
    if (error is AppException) return error.message;
    return 'Something went wrong. Please try again.';
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
