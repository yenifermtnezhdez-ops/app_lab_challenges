import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/main.dart';
import 'package:app_lab_challenges/screens/welcome_screen.dart';
import 'package:app_lab_challenges/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('la tarjeta de bienvenida ocupa casi toda la pantalla', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(432, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: WelcomeScreen(onExploreProducts: () {})),
      ),
    );

    final heroSize = tester.getSize(find.byKey(const Key('welcomeHero')));
    expect(heroSize.height, greaterThan(800));
    expect(heroSize.height, lessThan(900));
  });

  testWidgets('MarketLab inicia correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketLabApp());
    await tester.pumpAndSettle();

    expect(find.text('MarketLab'), findsOneWidget);
    expect(find.text('¡Bienvenido a\nMarketLab!'), findsOneWidget);
    expect(find.text('Explorar productos'), findsOneWidget);
    expect(find.text('Explora a tu manera'), findsNothing);
    expect(find.text('Personaliza tu perfil'), findsNothing);
    expect(find.byTooltip('Mi perfil'), findsNothing);
    expect(find.byTooltip('Iniciar sesión'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Explorar productos'));
    await tester.pumpAndSettle();

    expect(find.text('Buscar productos'), findsOneWidget);
    expect(find.text('Todos los productos'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(2));
    expect(find.text('Inicio'), findsNothing);
    expect(find.text('Perfil'), findsNothing);
  });

  testWidgets('el selector cambia y persiste el tema oscuro', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MarketLabApp());
    await tester.pump();

    expect(find.byTooltip('Cambiar a modo oscuro'), findsOneWidget);

    await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byTooltip('Cambiar a modo claro'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppTheme.dark.colorScheme.surface);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('marketlab_theme_mode'), 'dark');
  });

  testWidgets('la navegación inferior permite ir y volver del carrito', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MarketLabApp());
    await tester.pump();

    await tester.tap(find.text('Explorar productos'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Carrito'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mi carrito'), findsOneWidget);
    expect(find.text('Tu carrito está vacío'), findsOneWidget);

    await tester.tap(find.text('Seguir comprando'));
    await tester.pumpAndSettle();

    expect(find.text('Todos los productos'), findsOneWidget);
  });

  testWidgets('la navegación inferior contiene solo Productos y Carrito', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MarketLabApp());
    await tester.pump();

    await tester.tap(find.text('Explorar productos'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(2));
    expect(find.text('Inicio'), findsNothing);
    expect(find.text('Perfil'), findsNothing);
  });
}
