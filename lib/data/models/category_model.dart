import '../../core/utils/formatters.dart';
import '../../domain/entities/category_item.dart';

class CategoryModel extends CategoryItem {
  const CategoryModel({
    required super.slug,
    required super.name,
  });

  factory CategoryModel.fromDynamic(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final slug = (raw['slug'] as String? ?? '').trim();
      final name = (raw['name'] as String? ?? '').trim();
      final resolvedSlug = slug.isNotEmpty ? slug : name.toLowerCase();
      final resolvedName = name.isNotEmpty
          ? name
          : AppFormatters.formatCategoryLabel(resolvedSlug);
      return CategoryModel(slug: resolvedSlug, name: resolvedName);
    }

    if (raw is String) {
      final slug = raw.trim();
      return CategoryModel(
        slug: slug,
        name: AppFormatters.formatCategoryLabel(slug),
      );
    }

    return const CategoryModel(slug: 'general', name: 'General');
  }
}
