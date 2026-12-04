class ProductPayload {
  const ProductPayload({
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.thumbnail,
  });

  final String title;
  final String description;
  final double price;
  final String category;
  final String thumbnail;

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      'description': description.trim(),
      'price': price,
      'category': category.trim(),
      'thumbnail': thumbnail.trim(),
    };
  }
}
