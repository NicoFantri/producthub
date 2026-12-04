import '../../domain/entities/product.dart';

abstract final class AppFormatters {
  static String formatPrice(double price) => '\$${price.toStringAsFixed(2)}';

  static String formatRating(double rating) => rating.toStringAsFixed(1);

  static String formatDiscount(double discount) {
    if (discount <= 0) return '';
    return '-${discount.round()}%';
  }

  static String formatCategoryLabel(String slugOrName) {
    final cleaned = slugOrName.trim();
    if (cleaned.isEmpty) return 'General';
    return cleaned
        .split(RegExp(r'[-_\s]+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static String buildShareContent(Product product) {
    final buffer = StringBuffer()
      ..writeln(product.title)
      ..writeln('Price: ${formatPrice(product.price)}')
      ..writeln('Category: ${formatCategoryLabel(product.category)}');

    if (product.brand != null && product.brand!.trim().isNotEmpty) {
      buffer.writeln('Brand: ${product.brand}');
    }
    if (product.discountPercentage > 0) {
      buffer.writeln(
        'Discount: ${product.discountPercentage.toStringAsFixed(1)}%',
      );
    }
    buffer
      ..writeln('Rating: ${formatRating(product.rating)} / 5.0')
      ..writeln('Stock: ${product.stock}')
      ..writeln()
      ..write(product.description);

    return buffer.toString();
  }
}
