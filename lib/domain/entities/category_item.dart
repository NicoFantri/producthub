class CategoryItem {
  const CategoryItem({
    required this.slug,
    required this.name,
  });

  final String slug;
  final String name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryItem && other.slug == slug && other.name == name;
  }

  @override
  int get hashCode => Object.hash(slug, name);
}
