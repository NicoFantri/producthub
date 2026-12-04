import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_hub/core/errors/app_exception.dart';
import 'package:product_hub/domain/entities/category_item.dart';
import 'package:product_hub/domain/entities/product.dart';
import 'package:product_hub/domain/entities/product_page.dart';
import 'package:product_hub/domain/entities/product_payload.dart';
import 'package:product_hub/domain/repositories/product_repository.dart';
import 'package:product_hub/main.dart';
import 'package:product_hub/presentation/routes/app_routes.dart';

class _WidgetTestRepository implements ProductRepository {
  bool failOnFetch = false;

  final List<Product> _items = [
    const Product(
      id: 1,
      title: 'Essence Mascara',
      description: 'Long-lasting mascara.',
      category: 'beauty',
      price: 9.99,
      discountPercentage: 10.0,
      rating: 4.5,
      stock: 99,
      brand: 'Essence',
      thumbnail: '',
      images: [],
    ),
    const Product(
      id: 2,
      title: 'Pro Studio Laptop',
      description: 'Lightweight developer workstation.',
      category: 'laptops',
      price: 1299.0,
      discountPercentage: 5.0,
      rating: 4.8,
      stock: 12,
      brand: 'ProTech',
      thumbnail: '',
      images: [],
    ),
  ];

  @override
  Future<ProductPage> getProducts({int limit = 10, int skip = 0}) async {
    if (failOnFetch) {
      throw const NetworkException('No internet connection');
    }
    return ProductPage(
      products: _items.skip(skip).take(limit).toList(),
      total: _items.length,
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
    final matches = _items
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
    final matches = _items.where((p) => p.category == category).toList();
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
    return _items.firstWhere((p) => p.id == id);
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
    final base = existingProduct ?? _items.firstWhere((p) => p.id == id);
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
  testWidgets('renders catalog, handles search empty state, and retries error', (
    tester,
  ) async {
    final repo = _WidgetTestRepository()..failOnFetch = true;
    await tester.pumpWidget(
      ProductHubApp(
        productRepository: repo,
        initialRoute: AppRoutes.productList,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try Again'), findsOneWidget);

    repo.failOnFetch = false;
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Essence Mascara'), findsWidgets);
    expect(find.text('Pro Studio Laptop'), findsWidgets);
    expect(find.text('Shop Now'), findsOneWidget);
    expect(find.text('2 items'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('No matching products'), findsOneWidget);
    await tester.tap(find.text('Clear Search'));
    await tester.pumpAndSettle();

    expect(find.text('Essence Mascara'), findsWidgets);

    await tester.tap(find.byTooltip('Filter categories'));
    await tester.pumpAndSettle();
    expect(find.text('Filter by Category'), findsOneWidget);
    await tester.tap(find.text('Laptops').last);
    await tester.pumpAndSettle();
    expect(find.text('Pro Studio Laptop'), findsWidgets);
    expect(find.text('Essence Mascara'), findsNothing);
  });

  testWidgets('creates, views detail, adds to cart, edits, and deletes a product', (
    tester,
  ) async {
    final repo = _WidgetTestRepository();
    await tester.pumpWidget(
      ProductHubApp(
        productRepository: repo,
        initialRoute: AppRoutes.productList,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Product'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Image URL'), findsOneWidget);

    await tester.ensureVisible(find.text('Create Product'));
    await tester.tap(find.text('Create Product'));
    await tester.pump();
    expect(find.text('Product name is required.'), findsOneWidget);
    expect(find.text('Image URL is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name'),
      'Mechanical Keyboard',
    );
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laptops').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price (USD)'),
      '129.99',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Image URL'),
      'https://example.com/keyboard.png',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Tactile aluminum mechanical keyboard.',
    );

    await tester.ensureVisible(find.text('Create Product'));
    await tester.tap(find.text('Create Product'));
    await tester.pumpAndSettle();

    expect(find.text('Mechanical Keyboard'), findsWidgets);

    final createdCard = find.byKey(const ValueKey('product-card-195'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.tap(createdCard);
    await tester.pumpAndSettle();

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.byTooltip('Share product'), findsOneWidget);
    expect(find.byTooltip('Product options'), findsOneWidget);

    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    expect(
      find.text('Added 1 × "Mechanical Keyboard" to cart.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Product options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Product'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name'),
      'Mechanical Keyboard v2',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Mechanical Keyboard v2'), findsOneWidget);

    await tester.tap(find.byTooltip('Product options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Product'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Product'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mechanical Keyboard v2'), findsNothing);
    expect(find.text('Essence Mascara'), findsWidgets);

    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping Cart'), findsOneWidget);
  });

  testWidgets('renders cleanly across small phone and tablet viewports', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 640),
      Size(390, 844),
      Size(840, 1024),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final repo = _WidgetTestRepository();
      await tester.pumpWidget(
        ProductHubApp(
          key: ValueKey(size),
          productRepository: repo,
          initialRoute: AppRoutes.productList,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('ProductHub'), findsOneWidget);

      final firstCard = find.byKey(const ValueKey('product-card-1'));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.tap(firstCard);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Product Details'), findsOneWidget);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('starts on Onboarding with API products, supports Skip and Register -> Profile', (
    tester,
  ) async {
    final repo = _WidgetTestRepository();
    await tester.pumpWidget(ProductHubApp(productRepository: repo));
    await tester.pumpAndSettle();

    // Starts on Onboarding and showcases API product title
    expect(find.text('Explore Curated Products'), findsOneWidget);
    expect(find.text('Essence Mascara'), findsOneWidget);
    expect(find.text('Skip Register'), findsOneWidget);

    // Next -> Next -> reaches Register / Skip Register choice
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Search & Categories'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Your Catalog'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Skip Register'), findsWidgets);

    // Go to Register, test Login toggle inside Register, then Register -> Home
    await tester.tap(find.widgetWithText(FilledButton, 'Register'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Maya Lin',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'maya@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'password123',
    );

    final registerButton = find.widgetWithText(FilledButton, 'Register');
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Lands on Home after registering
    expect(find.text('ProductHub'), findsOneWidget);

    // Profile shows user + ONLY Cart and Saved (no Home, Onboarding, or Add Product)
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Maya Lin'), findsOneWidget);
    expect(find.text('maya@example.com'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('App Intro & Onboarding'), findsNothing);
    expect(find.text('Add New Product'), findsNothing);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('Onboarding Skip Register goes directly to Home catalog', (
    tester,
  ) async {
    final repo = _WidgetTestRepository();
    await tester.pumpWidget(ProductHubApp(productRepository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip Register'));
    await tester.pumpAndSettle();

    expect(find.text('ProductHub'), findsOneWidget);
    expect(find.text('New Arrival'), findsOneWidget);
  });
}
