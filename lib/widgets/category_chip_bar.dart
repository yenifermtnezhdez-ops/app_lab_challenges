import 'package:flutter/material.dart';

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

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool isAll = index == 0;
          final String? category = isAll ? null : categories[index - 1];

          final bool isSelected = selectedCategory == category;

          return ChoiceChip(
            label: Text(isAll ? 'Todas' : category!),
            selected: isSelected,
            onSelected: (_) {
              onCategorySelected(category);
            },
            selectedColor: theme.colorScheme.primary,
            backgroundColor: theme.colorScheme.surface,
            labelStyle: TextStyle(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
