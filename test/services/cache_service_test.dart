import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_lab_challenges/services/cache_service.dart';

void main() {
  late CacheService cacheService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cacheService = CacheService();
  });

  group('CacheService', () {
    test(
      'guarda y recupera correctamente una lista JSON con cachedAt',
      () async {
        final products = [
          {'id': 1, 'title': 'Demo'},
        ];
        await cacheService.saveJson('catalog_all', products);
        final result = await cacheService.readJson('catalog_all');
        expect(result, isNotNull);
        expect(result!['cachedAt'], isNotNull);
        expect(DateTime.tryParse(result['cachedAt'] as String), isNotNull);
        expect(result['data'], isA<List>());
        expect((result['data'] as List).length, 1);
        expect(result['data'][0]['title'], 'Demo');
      },
    );

    test('devuelve null y elimina una caché corrupta', () async {
      SharedPreferences.setMockInitialValues({'catalog_all': '{json_corrupto'});

      final result = await cacheService.readJson('catalog_all');

      expect(result, isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('catalog_all'), isFalse);
    });

    test('devuelve null cuando la clave no existe', () async {
      const key = 'catalog_inexistente';
      final result = await cacheService.readJson(key);
      expect(result, isNull);
    });
  });
}
