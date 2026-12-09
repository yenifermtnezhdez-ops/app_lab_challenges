
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/main.dart';

void main() {
  testWidgets('MarketLab inicia correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketLabApp());

  
    expect(find.text('MarketLab'), findsOneWidget);


    expect(find.text('Buscar productos...'), findsOneWidget);


    expect(find.text('Productos'), findsOneWidget);
  });
}
