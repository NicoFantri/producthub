class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    this.brand,
    this.sku,
    this.availabilityStatus,
    this.warrantyInformation,
    this.shippingInformation,
    this.isLocalOnly = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand;
  final String thumbnail;
  final List<String> images;
  final String? sku;
  final String? availabilityStatus;
  final String? warrantyInformation;
  final String? shippingInformation;
  final bool isLocalOnly;

  String get primaryImage {
    if (thumbnail.trim().isNotEmpty) return thumbnail.trim();
    if (images.isNotEmpty) return images.first.trim();
    return '';
  }

  List<String> get galleryImages {
    final unique = <String>{};
    for (final img in images) {
      final trimmed = img.trim();
      if (trimmed.isNotEmpty) unique.add(trimmed);
    }
    if (unique.isEmpty && thumbnail.trim().isNotEmpty) {
      unique.add(thumbnail.trim());
    }
    return unique.toList(growable: false);
  }

  Product copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    double? discountPercentage,
    double? rating,
    int? stock,
    String? brand,
    String? thumbnail,
    List<String>? images,
    String? sku,
    String? availabilityStatus,
    String? warrantyInformation,
    String? shippingInformation,
    bool? isLocalOnly,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      sku: sku ?? this.sku,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      warrantyInformation: warrantyInformation ?? this.warrantyInformation,
      shippingInformation: shippingInformation ?? this.shippingInformation,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.category == category &&
        other.price == price &&
        other.discountPercentage == discountPercentage &&
        other.rating == rating &&
        other.stock == stock &&
        other.brand == brand &&
        other.thumbnail == thumbnail &&
        other.isLocalOnly == isLocalOnly;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    price,
    discountPercentage,
    rating,
    stock,
    brand,
    thumbnail,
    isLocalOnly,
  );
}
