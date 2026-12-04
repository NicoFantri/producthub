import 'package:flutter_test/flutter_test.dart';
import 'package:product_hub/core/errors/app_exception.dart';
import 'package:product_hub/data/models/category_model.dart';
import 'package:product_hub/data/models/product_model.dart';

void main() {
  group('ProductModel & ProductPageModel', () {
    test('parses complete DummyJSON product payload', () {
      final model = ProductModel.fromJson({
        'id': 1,
        'title': 'Essence Mascara',
        'description': 'Volumizing mascara',
        'category': 'beauty',
        'price': 9.99,
        'discountPercentage': 10.48,
        'rating': 4.2,
        'stock': 99,
        'brand': 'Essence',
        'sku': 'BEA-001',
        'availabilityStatus': 'In Stock',
        'thumbnail': 'https://cdn.dummyjson.com/thumb.webp',
        'images': ['https://cdn.dummyjson.com/1.webp'],
      });

      expect(model.id, 1);
      expect(model.title, 'Essence Mascara');
      expect(model.price, 9.99);
      expect(model.discountPercentage, 10.48);
      expect(model.rating, 4.2);
      expect(model.stock, 99);
      expect(model.brand, 'Essence');
      expect(model.primaryImage, 'https://cdn.dummyjson.com/thumb.webp');
      expect(model.galleryImages, ['https://cdn.dummyjson.com/1.webp']);
    });

    test('parses minimal POST /products/add response safely', () {
      final model = ProductModel.fromJson({
        'id': 195,
        'title': 'Custom Desk Lamp',
        'description': 'Warm LED lamp',
        'category': 'home-decoration',
        'price': 45,
        'thumbnail': 'https://example.com/lamp.png',
      }, isLocalOnly: true);

      expect(model.id, 195);
      expect(model.price, 45.0);
      expect(model.discountPercentage, 0.0);
      expect(model.rating, 0.0);
      expect(model.stock, 0);
      expect(model.brand, isNull);
      expect(model.images, ['https://example.com/lamp.png']);
      expect(model.isLocalOnly, isTrue);
    });

    test('ProductPageModel computes pagination hasMore accurately', () {
      final page = ProductPageModel.fromJson({
        'products': [
          {
            'id': 1,
            'title': 'Item 1',
            'description': 'Desc',
            'category': 'beauty',
            'price': 10,
            'thumbnail': 'https://example.com/1.png',
          },
        ],
        'total': 194,
        'skip': 0,
        'limit': 10,
      });

      expect(page.products.length, 1);
      expect(page.total, 194);
      expect(page.hasMore, isTrue);

      final lastPage = ProductPageModel.fromJson({
        'products': [
          {
            'id': 194,
            'title': 'Last',
            'description': 'Desc',
            'category': 'beauty',
            'price': 10,
            'thumbnail': 'https://example.com/194.png',
          },
        ],
        'total': 194,
        'skip': 193,
        'limit': 10,
      });
      expect(lastPage.hasMore, isFalse);
    });

    test('ProductPageModel throws ParseException when products is invalid', () {
      expect(
        () => ProductPageModel.fromJson({'products': 'bad'}),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('CategoryModel', () {
    test('parses DummyJSON category object and string fallback', () {
      final fromObj = CategoryModel.fromDynamic({
        'slug': 'mens-shirts',
        'name': 'Mens Shirts',
        'url': 'https://dummyjson.com/products/category/mens-shirts',
      });
      expect(fromObj.slug, 'mens-shirts');
      expect(fromObj.name, 'Mens Shirts');

      final fromString = CategoryModel.fromDynamic('skin-care');
      expect(fromString.slug, 'skin-care');
      expect(fromString.name, 'Skin Care');
    });
  });
}
