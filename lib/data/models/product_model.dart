import '../../core/errors/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.thumbnail,
    required super.images,
    super.brand,
    super.sku,
    super.availabilityStatus,
    super.warrantyInformation,
    super.shippingInformation,
    super.isLocalOnly,
  });

  factory ProductModel.fromJson(
    Map<String, dynamic> json, {
    bool isLocalOnly = false,
  }) {
    final rawThumbnail = (json['thumbnail'] as String? ?? '').trim();
    final rawImages = (json['images'] as List<dynamic>?)
        ?.whereType<String>()
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toList(growable: false);

    final resolvedImages = (rawImages != null && rawImages.isNotEmpty)
        ? rawImages
        : (rawThumbnail.isNotEmpty ? <String>[rawThumbnail] : const <String>[]);

    final rawBrand = (json['brand'] as String?)?.trim();

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String? ?? '').trim(),
      description: (json['description'] as String? ?? '').trim(),
      category: (json['category'] as String? ?? 'general').trim(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: (rawBrand == null || rawBrand.isEmpty) ? null : rawBrand,
      thumbnail: rawThumbnail.isNotEmpty
          ? rawThumbnail
          : (resolvedImages.isNotEmpty ? resolvedImages.first : ''),
      images: resolvedImages,
      sku: _nullableTrimmed(json['sku']),
      availabilityStatus: _nullableTrimmed(json['availabilityStatus']),
      warrantyInformation: _nullableTrimmed(json['warrantyInformation']),
      shippingInformation: _nullableTrimmed(json['shippingInformation']),
      isLocalOnly: isLocalOnly,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      if (brand != null) 'brand': brand,
      'thumbnail': thumbnail,
      'images': images,
      if (sku != null) 'sku': sku,
      if (availabilityStatus != null) 'availabilityStatus': availabilityStatus,
      if (warrantyInformation != null)
        'warrantyInformation': warrantyInformation,
      if (shippingInformation != null)
        'shippingInformation': shippingInformation,
    };
  }

  static String? _nullableTrimmed(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class ProductPageModel extends ProductPage {
  const ProductPageModel({
    required super.products,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory ProductPageModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    if (rawProducts is! List) {
      throw const ParseException('Invalid product list payload.');
    }

    final products = rawProducts
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList(growable: false);

    return ProductPageModel(
      products: products,
      total: (json['total'] as num?)?.toInt() ?? products.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? products.length,
    );
  }
}
