import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/product_repository.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/routes/app_routes.dart';

void main() {
  runApp(const ProductHubApp());
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

class ProductHubApp extends StatelessWidget {
  const ProductHubApp({
    super.key,
    this.productRepository,
    this.initialRoute = AppRoutes.onboarding,
  });

  final ProductRepository? productRepository;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) => ApiClient(),
          dispose: (_, client) => client.dispose(),
        ),
        Provider<ProductRepository>(
          create: (context) =>
              productRepository ??
              ProductRepositoryImpl(
                ProductRemoteDataSourceImpl(context.read<ApiClient>()),
              ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (context) => ProductProvider.fromRepository(
            context.read<ProductRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'ProductHub',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: AppTheme.light(),
        initialRoute: initialRoute,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
