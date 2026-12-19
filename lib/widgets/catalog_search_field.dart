import 'package:flutter/material.dart';

/// Displays a search field for filtering catalog products.
class CatalogSearchField extends StatelessWidget {
  /// Controls the search field text and its current value.
  final TextEditingController controller;

  /// Callback invoked whenever the search text changes.
  final ValueChanged<String> onChanged;

  /// Optional node used to focus the search field from the promo banner.
  final FocusNode? focusNode;

  /// Creates a catalog search field with a controller and change callback.
  const CatalogSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: 'Buscar productos',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                suffixIcon: value.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Limpiar búsqueda',
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
