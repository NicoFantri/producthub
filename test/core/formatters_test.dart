import 'package:flutter_test/flutter_test.dart';
import 'package:product_hub/core/utils/formatters.dart';
import 'package:product_hub/domain/entities/product.dart';

void main() {
  group('AppFormatters', () {
    test('formats price, rating, discount, and category label cleanly', () {
      expect(AppFormatters.formatPrice(9.99), r'$9.99');
      expect(AppFormatters.formatPrice(10), r'$10.00');
      expect(AppFormatters.formatRating(4.56), '4.6');
      expect(AppFormatters.formatDiscount(10.48), '-10%');
      expect(AppFormatters.formatDiscount(0), '');
      expect(AppFormatters.formatCategoryLabel('mens-shirts'), 'Mens Shirts');
    });

    test('buildShareContent includes key product fields', () {
      const product = Product(
        id: 1,
        title: 'Essence Mascara',
        description: 'Dramatic lashes.',
        category: 'beauty',
        price: 9.99,
        discountPercentage: 10.5,
        rating: 4.3,
        stock: 50,
        brand: 'Essence',
        thumbnail: 'https://example.com/thumb.png',
        images: [],
      );

      final text = AppFormatters.buildShareContent(product);
      expect(text, contains('Essence Mascara'));
      expect(text, contains(r'Price: $9.99'));
      expect(text, contains('Category: Beauty'));
      expect(text, contains('Brand: Essence'));
      expect(text, contains('Discount: 10.5%'));
      expect(text, contains('Rating: 4.3 / 5.0'));
      expect(text, contains('Stock: 50'));
      expect(text, contains('Dramatic lashes.'));
    });
  });
}
