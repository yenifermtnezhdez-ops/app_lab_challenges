import 'dart:async';
import 'dart:convert';

import 'package:app_lab_challenges/services/catalog_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('CatalogService HTTP', () {
    test(
      'requests the HTTPS API without an artificial delay parameter',
      () async {
        late Uri requestedUri;
        final service = CatalogService(
          client: MockClient((request) async {
            requestedUri = request.url;
            return http.Response(
              jsonEncode({'products': [], 'total': 0, 'skip': 0, 'limit': 20}),
              200,
            );
          }),
        );
        addTearDown(service.dispose);

        await service.getProducts();

        expect(requestedUri.scheme, 'https');
        expect(requestedUri.host, 'dummyjson.com');
        expect(requestedUri.path, '/products');
        expect(requestedUri.queryParameters, {'limit': '20', 'skip': '0'});
      },
    );

    test('reports requests that exceed the configured timeout', () async {
      final response = Completer<http.Response>();
      final service = CatalogService(
        client: MockClient((request) => response.future),
        requestTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(service.dispose);

      await expectLater(
        service.getProducts(),
        throwsA(
          isA<CatalogServiceException>()
              .having(
                (error) => error.isConnectionError,
                'connection error',
                true,
              )
              .having(
                (error) => error.message,
                'message',
                contains('tardó demasiado'),
              ),
        ),
      );
    });
  });
}
