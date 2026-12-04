import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/category_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_payload.dart';
import '../providers/product_provider.dart';
import '../widgets/app_feedback.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/product_form.dart';

class EditProductScreen extends StatelessWidget {
  const EditProductScreen({super.key, required this.product});

  final Product product;

  Future<void> _submit(BuildContext context, ProductPayload payload) async {
    final provider = context.read<ProductProvider>();
    final result = await provider.updateProduct(
      id: product.id,
      payload: payload,
      fallbackProduct: product,
    );
    if (!context.mounted) return;

    AppFeedback.show(
      context,
      isError: !result.isSuccess,
      message:
          result.message ??
          (result.isSuccess
              ? 'Product updated successfully.'
              : 'Failed to update product.'),
    );

    if (result.isSuccess) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 66,
        leading: const AppBarBackButton(),
        title: const Text('Edit Product'),
      ),
      body: Selector<
        ProductProvider,
        ({List<CategoryItem> categories, bool isSubmitting})
      >(
        selector: (_, p) => (
          categories: p.categories,
          isSubmitting: p.isSubmitting,
        ),
        builder: (context, state, _) {
          return ProductForm(
            initialProduct: product,
            categories: state.categories,
            isSubmitting: state.isSubmitting,
            submitLabel: 'Save Changes',
            onSubmit: (payload) => _submit(context, payload),
          );
        },
      ),
    );
  }
}
