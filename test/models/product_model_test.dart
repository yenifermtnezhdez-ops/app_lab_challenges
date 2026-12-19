import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/models/product_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    test(
      'parsea correctamente un JSON válido y convierte precio int a double',
      () {
        final json = {
          'id': 1,
          'title': 'iPhone Demo',
          'description': 'Smartphone de prueba',
          'category': 'smartphones',
          'price': 999,
          'rating': 4.8,
          'thumbnail': 'https://example.com/img.png',
          'images': [
            'https://example.com/img-1.png',
            'https://example.com/img-2.png',
            '',
            42,
          ],
        };

        final product = ProductModel.fromJson(json);
        expect(product.id, 1);
        expect(product.title, 'iPhone Demo');
        expect(product.description, 'Smartphone de prueba');
        expect(product.category, 'smartphones');
        expect(product.price, 999.0);
        expect(product.rating, 4.8);
        expect(product.thumbnail, 'https://example.com/img.png');
        expect(product.images, [
          'https://example.com/img-1.png',
          'https://example.com/img-2.png',
        ]);
      },
    );

    test('usa valores por defecto cuando faltan campos o son nulos', () {
      final brokenJson = <String, dynamic>{
        'id': null,
        'title': null,
        'description': null,
        'category': null,
        'price': null,
        'rating': null,
        'thumbnail': null,
      };

      final product = ProductModel.fromJson(brokenJson);
      expect(product.id, 0);
      expect(product.title, 'Sin título');
      expect(product.description, '');
      expect(product.category, 'general');
      expect(product.price, 0.0);
      expect(product.rating, 0.0);
      expect(product.thumbnail, '');
      expect(product.images, isEmpty);
    });
  });
}
