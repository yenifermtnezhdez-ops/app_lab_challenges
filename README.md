# MarketLab — Flutter Marketplace

MarketLab es una aplicación móvil desarrollada con **Flutter** que permite consultar un catálogo de productos mediante la API REST de [DummyJSON](https://dummyjson.com/). Incluye búsqueda, filtros por categoría, paginación, detalles de productos y un carrito de compras.

El proyecto forma parte de la Fase 5 del curso de Flutter y aplica una arquitectura organizada por responsabilidades, administración de estado con Provider y almacenamiento local para ofrecer soporte cuando no hay conexión.

## Características principales

- **Catálogo de productos:** consulta y visualización de productos desde DummyJSON.
- **Flujo principal:** Home de bienvenida y acceso directo a Productos y Carrito.
- **Acceso rápido al carrito:** permite agregar productos desde la tarjeta sin salir del catálogo.
- **Categorías localizadas:** las categorías de DummyJSON se muestran en español y conservan sus identificadores originales para filtrar.
- **Paginación:** carga progresiva de productos para evitar solicitar todo el catálogo de una sola vez.
- **Búsqueda:** búsqueda de productos con un retraso controlado (*debounce*) de 450 ms.
- **Categorías:** consulta dinámica y filtrado de productos por categoría.
- **Detalle del producto:** visualización de información, descripción, precio y galería de imágenes disponibles.
- **Carrito de compras:** agregar productos, modificar cantidades, eliminar artículos y calcular subtotales y total.
- **Compra de demostración:** muestra la confirmación “Tu pedido va en camino” y vacía el carrito; indica claramente que no se realizó pago ni se generó un envío real.
- **Caché local:** almacenamiento de datos mediante SharedPreferences.
- **Estrategia SWR:** muestra información almacenada y posteriormente intenta actualizarla desde la API (*Stale-While-Revalidate*).
- **Modo sin conexión:** permite consultar los datos disponibles en caché y muestra un indicador cuando no hay conexión.
- **Estados de interfaz:** manejo de carga, contenido, resultados vacíos y errores.
- **Recuperación de errores:** opción para volver a intentar las solicitudes y actualizar el catálogo mediante *pull-to-refresh*.
- **Manejo de imágenes:** presentación de una alternativa cuando una imagen de producto no puede cargarse.
- **Tema claro y oscuro:** selector persistente con adaptación a Material 3 y al tema del dispositivo.

## Tecnologías y dependencias

| Tecnología | Uso |
|---|---|
| Flutter | Desarrollo de la aplicación móvil |
| Dart | Lenguaje de programación |
| Provider | Administración de estado |
| HTTP | Comunicación con la API REST |
| SharedPreferences | Almacenamiento local de caché |
| Flutter Test | Pruebas unitarias y de widgets |
| DummyJSON | Fuente de datos de productos |

## Arquitectura del proyecto

El código se organiza por responsabilidades para facilitar el mantenimiento y la reutilización.

```text
lib/
├── main.dart
├── models/
│   ├── cart_item_model.dart
│   └── product_model.dart
├── providers/
│   ├── app_theme_provider.dart
│   ├── cart_provider.dart
│   ├── catalog_provider.dart
├── screens/
│   ├── cart_screen.dart
│   ├── catalog_screen.dart
│   ├── order_confirmation_screen.dart
│   ├── product_detail_screen.dart
│   └── welcome_screen.dart
├── services/
│   ├── cache_service.dart
│   └── catalog_service.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   └── category_labels.dart
└── widgets/
    ├── cart_item_card.dart
    ├── cart_quantity_control.dart
    ├── cart_summary.dart
    ├── catalog_content.dart
    ├── catalog_header.dart
    ├── catalog_promo_banner.dart
    ├── catalog_search_field.dart
    ├── category_chip_bar.dart
    ├── empty_cart_view.dart
    ├── offline_banner.dart
    ├── product_card.dart
    ├── product_grid.dart
    └── theme_mode_button.dart

test/
├── catalog_provider_test.dart
├── catalog_service_test.dart
├── widget_test.dart
├── models/
│   └── product_model_test.dart
├── providers/
│   └── app_theme_provider_test.dart
├── screens/
│   ├── cart_screen_test.dart
│   └── product_detail_screen_test.dart
├── services/
│   ├── catalog_service_http_test.dart
│   └── cache_service_test.dart
└── widgets/
    ├── catalog_content_test.dart
    ├── catalog_controls_test.dart
    ├── product_card_test.dart
    └── product_grid_test.dart
```

### Responsabilidad de cada capa

- **models/:** representa los datos de productos y artículos del carrito.
- **services/:** gestiona las solicitudes HTTP y el almacenamiento local.
- **providers/:** administra los estados, datos y operaciones del catálogo, el carrito y el tema.
- **screens/:** contiene Home, catálogo, carrito, detalle del producto y confirmación de compra simulada.
- **widgets/:** contiene componentes reutilizables de la interfaz.
- **theme/ y utils/:** centralizan los temas visuales y las etiquetas de categoría en español.
- **test/:** contiene pruebas unitarias, de servicios, proveedores y widgets.

## API utilizada

La aplicación consume la API pública de DummyJSON.

**URL base:**

```text
https://dummyjson.com
```

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/products?limit=20&skip=...` | Obtiene productos paginados. |
| GET | `/products/search?q=...` | Busca productos por texto. |
| GET | `/products/category/{category}` | Filtra productos por categoría. |
| GET | `/products/category-list` | Obtiene las categorías disponibles. |

Las respuestas JSON se transforman en modelos para mantener separada la estructura de datos de la interfaz.

## Requisitos previos

Antes de ejecutar el proyecto, es necesario contar con:

- Flutter SDK compatible con Dart `^3.13.5`.
- Dart SDK.
- Android Studio o Visual Studio Code.
- Un emulador Android o dispositivo físico configurado.

## Instalación y ejecución

1. Clonar el repositorio:

```bash
git clone https://github.com/yenifermtnezhdez-ops/app_lab_challenges.git
```

2. Entrar en la carpeta:

```bash
cd app_lab_challenges
```

3. Instalar las dependencias:

```bash
flutter pub get
```

4. Ejecutar la aplicación:

```bash
flutter run
```

Se requiere conexión a Internet para consultar los datos nuevos de DummyJSON. La información previamente almacenada puede estar disponible mediante la caché local.

## Análisis y pruebas

Para comprobar la calidad del código:

```bash
flutter analyze
```

Para ejecutar las pruebas automatizadas:

```bash
flutter test
```

Para generar la aplicación Android en modo release:

```bash
flutter build apk --release
```

El APK generado se encuentra en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Pruebas implementadas

El proyecto incluye pruebas para verificar:

- Conversión de respuestas JSON a modelos de productos.
- Manejo de valores ausentes o nulos.
- Almacenamiento y recuperación de datos en caché.
- Manejo de entradas de caché corruptas.
- Comportamiento de los servicios y proveedores.
- Navegación desde Home al catálogo y entre Productos y Carrito.
- Confirmación de compra simulada y limpieza del carrito.
- Renderizado e interacción de las tarjetas de productos.

## Reglas de desarrollo

El proyecto utiliza `RULES.md` como referencia para mantener una arquitectura organizada y establecer criterios de trabajo:

- Separar la lógica de negocio de la interfaz.
- Centralizar las solicitudes HTTP en los servicios.
- Validar los códigos de respuesta de la API.
- Controlar los estados de carga, éxito, vacío y error.
- Priorizar componentes reutilizables y constructores `const`.
- Ejecutar el análisis y las pruebas después de cada cambio.
- Seguir el sistema visual documentado en [`RULES.md`](./RULES.md), incluido el uso de colores semánticos para ambos temas.
- Mantener en Inicio el patrón de tienda (promoción, búsqueda, recomendaciones, categorías y catálogo) y ofrecer acciones primarias de compra visibles en el detalle.

## Diseño visual

MarketLab tiene una identidad propia: verde bosque `#145C4B`, menta `#D9F0E8`,
neutros claros y superficies carbón en modo oscuro. La experiencia busca
transmitir confianza y calma: la fotografía y el precio del producto son
protagonistas, las tarjetas comparten una misma forma y elevación, y las
animaciones son breves y funcionales. Toma principios generales de diseño
comercial (descubrimiento → catálogo → detalle), sin copiar la identidad visual
de otra marca.

Consulta [`RULES.md`](./RULES.md) para la paleta completa, roles para ambos
temas, reglas de tarjetas, accesibilidad, movimiento y referencias que guían
futuros cambios estéticos.

Referencias consultadas:

- [Material 3 — Color roles](https://m3.material.io/styles/color/roles)
- [Material 3 — Typography](https://m3.material.io/styles/typography/type-scale-tokens)
- [Material 3 — Cards](https://m3.material.io/components/cards/overview)
- [Material 3 — Motion](https://m3.material.io/styles/motion/overview)
- [Flutter — Card](https://api.flutter.dev/flutter/material/Card-class.html) e
  [InkWell](https://api.flutter.dev/flutter/material/InkWell-class.html)
- [Apple — Human Interface Guidelines: Color](https://developer.apple.com/design/human-interface-guidelines/color)
- [Apple — Human Interface Guidelines: Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [Shopify — Polaris design system](https://shopify.dev/docs/api/polaris)
- [Flutter — Build and release an Android app](https://docs.flutter.dev/deployment/android)

Las referencias se usaron para orientar jerarquía, color semántico y consistencia
entre pantallas; la paleta verde/menta y el icono MarketLab son propios.

## APK Android y distribución

El permiso `INTERNET` debe permanecer en `android/app/src/main/AndroidManifest.xml`
para que esté presente en el manifiesto combinado de `release`. La configuración
actual de Gradle firma el APK release con la clave debug del proyecto: sirve para
instalación y pruebas internas, pero **no** es una firma válida para publicar o
distribuir una actualización a usuarios. Para publicar, configura una clave de
firma privada proporcionada por el responsable del producto siguiendo la guía
oficial de Flutter; no guardes contraseñas o keystores en el repositorio.
El `applicationId` actual (`com.example.app_lab_challenges`) también es un
identificador de plantilla; el responsable debe confirmar el identificador de
paquete definitivo antes de publicar, ya que cambiarlo después afecta la
identidad de instalación y las actualizaciones.

## Verificación de esta entrega

- Causa del fallo de red corregida: el APK release combinado ahora incluye
  `android.permission.INTERNET` en el manifiesto.
- Las cuatro rutas usadas (catálogo, búsqueda, categoría y lista de categorías)
  respondieron HTTP 200 con JSON válido durante la comprobación.
- `flutter analyze` terminó sin observaciones y `flutter test` pasó las 45
  pruebas, incluidas las de timeout HTTP y persistencia/alternancia de tema.
- El APK release se instaló y abrió en el emulador Android. La interfaz mostró
  productos del catálogo y categorías cargados desde DummyJSON; el cambio a
  modo oscuro permaneció después de cerrar y volver a abrir la app.
- APK release regenerado tras los cambios de navegación: `build/app/outputs/flutter-apk/app-release.apk` (49.9 MB).
- No había un teléfono físico conectado. La validación instalada se hizo en el
  emulador Android disponible. El archivo está firmado con la clave debug del
  proyecto; es instalable para pruebas, pero requiere una clave privada de
  distribución antes de publicarse.

El botón de compra conserva su aviso de “próximamente”: DummyJSON sirve para
demostrar el catálogo, pero el proyecto no integra un sistema real de pedidos o
pagos. No se simulan transacciones ni se inventan credenciales.

## Alcance del proyecto

MarketLab es un proyecto académico enfocado en el consumo de APIs REST, gestión de estado, almacenamiento local, funcionamiento sin conexión, refactorización y pruebas automatizadas.

---

**Proyecto:** App Lab Challenges — Fase 5
**Nombre de la aplicación:** MarketLab
**Framework:** Flutter
**API:** DummyJSON
