# MarketLab — Flutter Marketplace

MarketLab es una aplicación móvil desarrollada con **Flutter** que permite consultar un catálogo de productos mediante la API REST de [DummyJSON](https://dummyjson.com/). Incluye búsqueda, filtros por categoría, paginación, detalles de productos y un carrito de compras.

El proyecto forma parte de la Fase 5 del curso de Flutter y aplica una arquitectura organizada por responsabilidades, administración de estado con Provider y almacenamiento local para ofrecer soporte cuando no hay conexión.

## Características principales

- **Catálogo de productos:** consulta y visualización de productos desde DummyJSON.
- **Paginación:** carga progresiva de productos para evitar solicitar todo el catálogo de una sola vez.
- **Búsqueda:** búsqueda de productos con un retraso controlado (*debounce*) de 450 ms.
- **Categorías:** consulta dinámica y filtrado de productos por categoría.
- **Detalle del producto:** visualización de información, descripción, precio e imagen.
- **Carrito de compras:** agregar productos, modificar cantidades, eliminar artículos y calcular subtotales y total.
- **Caché local:** almacenamiento de datos mediante SharedPreferences.
- **Estrategia SWR:** muestra información almacenada y posteriormente intenta actualizarla desde la API (*Stale-While-Revalidate*).
- **Modo sin conexión:** permite consultar los datos disponibles en caché y muestra un indicador cuando no hay conexión.
- **Estados de interfaz:** manejo de carga, contenido, resultados vacíos y errores.
- **Recuperación de errores:** opción para volver a intentar las solicitudes y actualizar el catálogo mediante *pull-to-refresh*.
- **Manejo de imágenes:** presentación de una alternativa cuando una imagen de producto no puede cargarse.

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
│   ├── cart_provider.dart
│   └── catalog_provider.dart
├── screens/
│   ├── cart_screen.dart
│   ├── catalog_screen.dart
│   └── product_detail_screen.dart
├── services/
│   ├── cache_service.dart
│   └── catalog_service.dart
└── widgets/
    ├── cart_item_card.dart
    ├── cart_quantity_control.dart
    ├── cart_summary.dart
    ├── catalog_content.dart
    ├── catalog_header.dart
    ├── catalog_search_field.dart
    ├── category_chip_bar.dart
    ├── empty_cart_view.dart
    ├── offline_banner.dart
    ├── product_card.dart
    └── product_grid.dart

test/
├── catalog_provider_test.dart
├── catalog_service_test.dart
├── widget_test.dart
├── models/
│   └── product_model_test.dart
├── services/
│   └── cache_service_test.dart
└── widgets/
    └── product_card_test.dart
```

### Responsabilidad de cada capa

- **models/:** representa los datos de productos y artículos del carrito.
- **services/:** gestiona las solicitudes HTTP y el almacenamiento local.
- **providers/:** administra los estados, los datos y las operaciones del catálogo y del carrito.
- **screens/:** contiene las pantallas principales de la aplicación.
- **widgets/:** contiene componentes reutilizables de la interfaz.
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
- Renderizado e interacción de las tarjetas de productos.

## Reglas de desarrollo

El proyecto utiliza `RULES.md` como referencia para mantener una arquitectura organizada y establecer criterios de trabajo:

- Separar la lógica de negocio de la interfaz.
- Centralizar las solicitudes HTTP en los servicios.
- Validar los códigos de respuesta de la API.
- Controlar los estados de carga, éxito, vacío y error.
- Priorizar componentes reutilizables y constructores `const`.
- Ejecutar el análisis y las pruebas después de cada cambio.

## Alcance del proyecto

MarketLab es un proyecto académico enfocado en el consumo de APIs REST, gestión de estado, almacenamiento local, funcionamiento sin conexión, refactorización y pruebas automatizadas.

---

**Proyecto:** App Lab Challenges — Fase 5
**Nombre de la aplicación:** MarketLab
**Framework:** Flutter
**API:** DummyJSON
