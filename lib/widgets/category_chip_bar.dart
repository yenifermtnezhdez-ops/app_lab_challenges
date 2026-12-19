import 'package:flutter/material.dart';

import '../utils/category_labels.dart';

/// Displays horizontally scrollable chips for filtering product categories.
class CategoryChipBar extends StatelessWidget {
  /// Available product categories.
  final List<String> categories;

  /// Currently selected category, or null when all categories are selected.
  final String? selectedCategory;

  /// Callback invoked when a category is selected.
  final ValueChanged<String?> onCategorySelected;

  /// Creates a category filter bar with the available categories.
  const CategoryChipBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transitionDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool isAll = index == 0;
          final String? category = isAll ? null : categories[index - 1];

          final bool isSelected = selectedCategory == category;

          return Semantics(
            button: true,
            selected: isSelected,
            child: AnimatedContainer(
              duration: transitionDuration,
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => onCategorySelected(category),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Center(
                    child: Text(
                      isAll ? 'Todas' : displayCategoryName(category!),
                      style: TextStyle(
                        color: isSelected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
