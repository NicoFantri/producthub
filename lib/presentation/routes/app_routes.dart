import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../screens/add_product_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/edit_product_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/product_list_screen.dart';

class ProductDetailArgs {
  const ProductDetailArgs({
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;
}

class EditProductArgs {
  const EditProductArgs({required this.product});

  final Product product;
}

class AuthArgs {
  const AuthArgs({this.navigateToHomeOnSuccess = false});

  final bool navigateToHomeOnSuccess;
}

abstract final class AppRoutes {
  static const String productList = '/products';
  static const String productDetail = '/products/detail';
  static const String addProduct = '/products/add';
  static const String editProduct = '/products/edit';
  static const String onboarding = '/';
  static const String auth = '/auth';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case productList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProductListScreen(),
        );
      case productDetail:
        final args = settings.arguments;
        if (args is ProductDetailArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ProductDetailScreen(
              productId: args.productId,
              initialProduct: args.initialProduct,
            ),
          );
        }
        return _notFoundRoute(settings);
      case addProduct:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddProductScreen(),
        );
      case editProduct:
        final args = settings.arguments;
        if (args is EditProductArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => EditProductScreen(product: args.product),
          );
        }
        return _notFoundRoute(settings);
      case onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case auth:
        final args = settings.arguments;
        final goHome = args is AuthArgs ? args.navigateToHomeOnSuccess : false;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AuthScreen(navigateToHomeOnSuccess: goHome),
        );
      default:
        return _notFoundRoute(settings);
    }
  }

  static Route<dynamic> _notFoundRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const ProductListScreen(),
    );
  }
}
