import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/category_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_payload.dart';
import 'product_image.dart';

class ProductForm extends StatefulWidget {
  const ProductForm({
    super.key,
    required this.categories,
    required this.isSubmitting,
    required this.submitLabel,
    required this.onSubmit,
    this.initialProduct,
  });

  final Product? initialProduct;
  final List<CategoryItem> categories;
  final bool isSubmitting;
  final String submitLabel;
  final Future<void> Function(ProductPayload payload) onSubmit;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  static const List<CategoryItem> _fallbackCategories = [
    CategoryItem(slug: 'beauty', name: 'Beauty'),
    CategoryItem(slug: 'fragrances', name: 'Fragrances'),
    CategoryItem(slug: 'furniture', name: 'Furniture'),
    CategoryItem(slug: 'groceries', name: 'Groceries'),
    CategoryItem(slug: 'home-decoration', name: 'Home Decoration'),
    CategoryItem(slug: 'laptops', name: 'Laptops'),
    CategoryItem(slug: 'smartphones', name: 'Smartphones'),
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageController;

  String? _selectedCategory;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProduct;
    _nameController = TextEditingController(text: initial?.title ?? '');
    _descriptionController = TextEditingController(
      text: initial?.description ?? '',
    );
    _priceController = TextEditingController(
      text: initial != null ? initial.price.toStringAsFixed(2) : '',
    );
    _imageController = TextEditingController(text: initial?.primaryImage ?? '');
    _selectedCategory = initial?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  List<CategoryItem> _resolvedCategories() {
    final base = widget.categories.isNotEmpty
        ? widget.categories
        : _fallbackCategories;
    final items = List<CategoryItem>.from(base);

    final selected = _selectedCategory?.trim() ?? '';
    if (selected.isNotEmpty && !items.any((c) => c.slug == selected)) {
      items.insert(
        0,
        CategoryItem(
          slug: selected,
          name: AppFormatters.formatCategoryLabel(selected),
        ),
      );
    }
    return items;
  }

  Future<void> _handleSubmit() async {
    if (widget.isSubmitting) return;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      if (_autovalidateMode == AutovalidateMode.disabled) {
        setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      }
      return;
    }

    FocusScope.of(context).unfocus();

    final parsedPrice = double.parse(
      _priceController.text.trim().replaceAll(',', '.'),
    );

    final payload = ProductPayload(
      title: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: parsedPrice,
      category: _selectedCategory!.trim(),
      thumbnail: _imageController.text.trim(),
    );

    await widget.onSubmit(payload);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryItems = _resolvedCategories();
    final activeCategory =
        (_selectedCategory != null &&
            categoryItems.any((c) => c.slug == _selectedCategory))
        ? _selectedCategory
        : null;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Product Details', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'All fields are required. Changes sync immediately with your active catalog.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _nameController,
                  enabled: !widget.isSubmitting,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'e.g. Wireless Noise-Canceling Headphones',
                  ),
                  validator: ProductValidators.validateName,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: activeCategory,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    hintText: 'Select a category',
                  ),
                  items: categoryItems
                      .map(
                        (category) => DropdownMenuItem<String>(
                          value: category.slug,
                          child: Text(
                            category.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: widget.isSubmitting
                      ? null
                      : (value) => setState(() => _selectedCategory = value),
                  validator: ProductValidators.validateCategory,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _priceController,
                  enabled: !widget.isSubmitting,
                  textInputAction: TextInputAction.next,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (USD)',
                    hintText: '0.00',
                    prefixText: '\$ ',
                  ),
                  validator: ProductValidators.validatePrice,
                ),
                const SizedBox(height: AppSpacing.md),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _imageController,
                  builder: (context, value, _) {
                    final trimmed = value.text.trim();
                    final isValidPreview =
                        ProductValidators.validateImageUrl(trimmed) == null;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: ProductNetworkImage(
                            imageUrl: isValidPreview ? trimmed : '',
                            borderRadius: AppRadius.control,
                            placeholderIconSize: 22,
                            cacheWidth: 160,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextFormField(
                            controller: _imageController,
                            enabled: !widget.isSubmitting,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: 'Image URL',
                              hintText: 'https://example.com/product.jpg',
                              helperText:
                                  'Copy direct image address (http/https)',
                              suffixIcon: trimmed.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear URL',
                                      onPressed: widget.isSubmitting
                                          ? null
                                          : _imageController.clear,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                    )
                                  : null,
                            ),
                            validator: ProductValidators.validateImageUrl,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !widget.isSubmitting,
                  minLines: 3,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText:
                        'Describe key specifications, materials, or highlights...',
                    alignLabelWithHint: true,
                  ),
                  validator: ProductValidators.validateDescription,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: widget.isSubmitting ? null : _handleSubmit,
                  child: widget.isSubmitting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                '${widget.submitLabel}...',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      : Text(widget.submitLabel),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
