import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_hub/core/errors/app_exception.dart';
import 'package:product_hub/core/network/api_client.dart';
import 'package:product_hub/data/datasources/product_remote_datasource.dart';
import 'package:product_hub/data/repositories/product_repository_impl.dart';
import 'package:product_hub/domain/entities/product.dart';
import 'package:product_hub/domain/entities/product_payload.dart';

void main() {
  group('ProductRepositoryImpl + ApiClient', () {
    test('getProducts calls /products with limit and skip', () async {
      Uri? capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'products': [
              {
                'id': 1,
                'title': 'Phone',
                'description': 'Smart phone',
                'category': 'smartphones',
                'price': 499.0,
                'discountPercentage': 12.0,
                'rating': 4.7,
                'stock': 20,
                'thumbnail': 'https://example.com/phone.png',
              },
            ],
            'total': 1,
            'skip': 0,
            'limit': 10,
          }),
          200,
        );
      });

      final repo = ProductRepositoryImpl(
        ProductRemoteDataSourceImpl(ApiClient(client: client)),
      );
      final page = await repo.getProducts(limit: 10, skip: 0);

      expect(capturedUri?.path, '/products');
      expect(capturedUri?.queryParameters['limit'], '10');
      expect(capturedUri?.queryParameters['skip'], '0');
      expect(page.products.single.title, 'Phone');
    });

    test('updateProduct preserves existing metadata and handles local-only 404', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        return http.Response(
          jsonEncode({'message': "Product with id '195' not found"}),
          404,
        );
      });

      final repo = ProductRepositoryImpl(
        ProductRemoteDataSourceImpl(ApiClient(client: client)),
      );

      const existingLocal = Product(
        id: 195,
        title: 'Old Local',
        description: 'Old Desc',
        category: 'beauty',
        price: 15,
        discountPercentage: 5,
        rating: 4.5,
        stock: 10,
        thumbnail: 'https://example.com/old.png',
        images: ['https://example.com/old.png'],
        isLocalOnly: true,
      );

      final updated = await repo.updateProduct(
        id: 195,
        existingProduct: existingLocal,
        payload: const ProductPayload(
          title: 'New Local',
          description: 'New Desc',
          price: 25,
          category: 'beauty',
          thumbnail: 'https://example.com/new.png',
        ),
      );

      expect(updated.id, 195);
      expect(updated.title, 'New Local');
      expect(updated.price, 25);
      expect(updated.rating, 4.5);
      expect(updated.stock, 10);
      expect(updated.isLocalOnly, isTrue);
    });

    test('throws ServerException on 500 server responses', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'message': 'Internal Error'}), 500),
      );

      final repo = ProductRepositoryImpl(
        ProductRemoteDataSourceImpl(ApiClient(client: client)),
      );

      expect(
        () => repo.getProducts(),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
