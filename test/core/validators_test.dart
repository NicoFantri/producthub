import 'package:flutter_test/flutter_test.dart';
import 'package:product_hub/core/utils/validators.dart';

void main() {
  group('ProductValidators', () {
    test('validateName rejects empty or short values and accepts valid names', () {
      expect(ProductValidators.validateName(null), isNotNull);
      expect(ProductValidators.validateName('   '), isNotNull);
      expect(ProductValidators.validateName('A'), isNotNull);
      expect(ProductValidators.validateName('Mechanical Keyboard'), isNull);
    });

    test('validateDescription rejects empty or too short values', () {
      expect(ProductValidators.validateDescription(null), isNotNull);
      expect(ProductValidators.validateDescription('  '), isNotNull);
      expect(ProductValidators.validateDescription('abc'), isNotNull);
      expect(
        ProductValidators.validateDescription('Compact wireless keyboard.'),
        isNull,
      );
    });

    test('validatePrice accepts positive numbers and rejects zero or negative', () {
      expect(ProductValidators.validatePrice(''), isNotNull);
      expect(ProductValidators.validatePrice('abc'), isNotNull);
      expect(ProductValidators.validatePrice('0'), isNotNull);
      expect(ProductValidators.validatePrice('-5.50'), isNotNull);
      expect(ProductValidators.validatePrice('19.99'), isNull);
      expect(ProductValidators.validatePrice('19,99'), isNull);
    });

    test('validateCategory requires a non-empty slug', () {
      expect(ProductValidators.validateCategory(null), isNotNull);
      expect(ProductValidators.validateCategory(''), isNotNull);
      expect(ProductValidators.validateCategory('beauty'), isNull);
    });

    test('validateImageUrl requires a valid http/https URL', () {
      expect(ProductValidators.validateImageUrl(''), isNotNull);
      expect(ProductValidators.validateImageUrl('not-a-url'), isNotNull);
      expect(ProductValidators.validateImageUrl('ftp://example.com/a.png'), isNotNull);
      expect(ProductValidators.validateImageUrl('https:///missing-host.png'), isNotNull);
      expect(
        ProductValidators.validateImageUrl('data:image/png;base64,AAAA'),
        isNotNull,
      );
      expect(
        ProductValidators.validateImageUrl('https://cdn.dummyjson.com/img.webp'),
        isNull,
      );
    });

    test('validates full name, email, and password cleanly', () {
      expect(ProductValidators.validateFullName(''), isNotNull);
      expect(ProductValidators.validateFullName('Alex'), isNull);
      expect(ProductValidators.validateEmail('bad-email'), isNotNull);
      expect(ProductValidators.validateEmail('alex@example.com'), isNull);
      expect(ProductValidators.validatePassword('12345'), isNotNull);
      expect(ProductValidators.validatePassword('123456'), isNull);
    });
  });
}
