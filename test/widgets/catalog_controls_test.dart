import 'package:app_lab_challenges/theme/app_theme.dart';
import 'package:app_lab_challenges/widgets/catalog_promo_banner.dart';
import 'package:app_lab_challenges/widgets/catalog_search_field.dart';
import 'package:app_lab_challenges/widgets/category_chip_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el banner compacto permite explorar sin desbordarse', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);

    var explored = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: CatalogPromoBanner(
                imageUrl: null,
                onExplore: () => explored = true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Explorar'));
    await tester.pump();

    expect(explored, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el buscador conserva el control para limpiar', (tester) async {
    final controller = TextEditingController(text: 'phone');
    addTearDown(controller.dispose);
    String? query;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatalogSearchField(
            controller: controller,
            onChanged: (value) => query = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Limpiar búsqueda'));
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(query, isEmpty);
  });

  testWidgets('seleccionar una categoría conserva el callback', (tester) async {
    String? selectedCategory;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CategoryChipBar(
              categories: const ['beauty', 'furniture'],
              selectedCategory: selectedCategory,
              onCategorySelected: (category) {
                setState(() => selectedCategory = category);
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Belleza'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(selectedCategory, 'beauty');
    expect(tester.takeException(), isNull);
  });
}
