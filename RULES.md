
# Architecture Rules — App Lab Module 5

## Folder Structure

- Separate responsibilities into `models/`, `services/`, `providers/`, `widgets/`, and `screens/`.
- Do not perform HTTP requests or filtering logic inside widgets.
- Models must accurately represent the JSON structures returned by APIs.
- Services are responsible for HTTP requests and response handling.

## API and State Management

- Always validate `response.statusCode`.
- Handle network errors using `try-catch`.
- Every screen that displays remote data must handle four states: loading, success, empty, and error.
- Do not invent API fields or data structures.
- Inspect actual JSON responses before creating models.

## Code Quality

- Prefer `const` constructors whenever possible.
- Keep code organized and reusable.
- Avoid code duplication.
- Run `flutter analyze` after every change.
- Fix errors before moving on to another task.

## MarketLab Design System

- **Brand character:** MarketLab should feel calm, dependable, approachable, and
  easy to browse. Let product photography and clear prices lead; use forest
  green as a deliberate accent, not as a background for every surface. Take
  general marketplace patterns as inspiration, but do not reproduce another
  brand's logo, palette, illustrations, or distinctive composition.
- **Light palette:** use Material 3 color roles from `AppTheme` rather than
  hardcoding colors in screens and widgets.

  | Role | Color | Use |
  |---|---|---|
  | Primary | `#145C4B` | Main actions, selected controls, prices |
  | Secondary | `#D9F0E8` | Soft selected surfaces and metadata |
  | Background | `#F7F9F8` | App canvas |
  | Card surface | `#FFFFFF` | Product and cart cards |
  | Main text | `#202B27` | Headings and primary content |
  | Border | `#E6ECE9` | Outlines and dividers |
  | Rating accent | `#D49A33` | Star icon only (`AppTheme.ratingAccent`) |
  | Promo gradient | `#16493B` → `#092A22` | Catalog promo banner only |

- **Dark palette:** preserve semantic contrast using primary `#91CBB6`,
  secondary `#B7DCCF`, background `#111915`, raised card `#1B2420`,
  elevated surface `#2A3530`, main text `#EAF2EE`, secondary text `#B1BDB7`,
  and border `#3B4942`. Use `AppTheme`/`ColorScheme` roles so state colors adapt
  with the selected theme.
- **Typography:** retain the platform sans-serif and Material text styles.
  Reserve `display`/`headline` for page hierarchy, `title` for product and
  section names, and `body`/`label` for descriptions, metadata, and controls.
  Keep product titles readable at larger system text sizes; use ellipsis only
  where a card's fixed height requires it.
- **Spacing and shape:** use an 8 px spacing rhythm, 16 px page gutters, and
  12–20 px separation between related groups. Primary/secondary buttons use
  14 px corners, inputs 16 px, cards 20 px, and compact chips/badges 8–12 px.
  Keep interactive targets at least 48 px high.
- **Cards:** rely on the shared `CardThemeData`: white/surface-container fill,
  20 px corners, a quiet outline, and elevation 1 with a restrained shadow.
  Product cards keep imagery prominent (`BoxFit.contain`), align titles/prices
  consistently, and use the real API rating. Cart cards reuse the same theme
  rather than defining competing radius, shadow, or surface styles. Use an
  outlined or filled surface for secondary content instead of stacking shadows.
- **Color meaning:** use the brand green consistently for primary actions and
  selection; use the amber accent only for rating stars. Keep success, warning,
  and error feedback on semantic theme roles. Do not use color as the only
  indicator of a state; pair it with text, iconography, or shape.
- **Motion:** animations must clarify state or give brief feedback, not decorate
  every interaction. Keep transitions short (about 160–220 ms), use
  `Curves.easeOutCubic` for entering/selection feedback, and avoid repeated or
  looping motion. Product-card entry is a subtle fade/scale; category selection
  and gallery position changes are brief. Always respect
  `MediaQuery.disableAnimationsOf(context)` and provide the same information
  without motion.
- **Components and accessibility:** use Material icons, useful tooltips for
  icon-only actions, and the shared color scheme for selected, loading, empty,
  offline, and error states. Keep image fallbacks legible in both themes and
  avoid overflow at narrow widths or increased text scale.
- Keep Home as the entry screen with a direct route into the store. The store's
  bottom navigation contains only Products and Cart; do not add sign-in or
  profile entry points unless specifically requested. Product cards may offer a
  quick-add action; details keep the main add-to-cart action visible at the
  bottom.
- Use actual API values for product price, rating, and imagery. Do not fabricate
  markdown discounts, stock availability, or delivery estimates. The checkout
  is a local simulation only: always label it as a demo, state that no payment
  or shipment was created, and never present it as a real order.
- **Design references (principles only):**
  [Material 3 color roles](https://m3.material.io/styles/color/roles),
  [typography](https://m3.material.io/styles/typography/type-scale-tokens),
  [cards](https://m3.material.io/components/cards/overview), and
  [motion](https://m3.material.io/styles/motion/overview);
  Flutter's [Card](https://api.flutter.dev/flutter/material/Card-class.html)
  and [InkWell](https://api.flutter.dev/flutter/material/InkWell-class.html)
  component guidance; Apple's [color](https://developer.apple.com/design/human-interface-guidelines/color)
  and [motion](https://developer.apple.com/design/human-interface-guidelines/motion)
  guidance; and [Shopify Polaris](https://shopify.dev/docs/api/polaris) for
  consistency across commerce surfaces. These inform role-based color,
  restrained motion, and reusable cards; they are not templates to copy.

## AI Agent Workflow

- Read these rules before modifying the project.
- Propose the architecture before generating screens.
- Work in small, specific tasks.
- Do not modify files outside the requested task without authorization.
