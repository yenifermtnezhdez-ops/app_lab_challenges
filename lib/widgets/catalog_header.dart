import 'package:flutter/material.dart';

/// Displays the catalog title, product count, and last update timestamp.
class CatalogHeader extends StatelessWidget {
  /// Number of products currently displayed.
  final int productCount;

  /// Total number of products available in the catalog.
  final int total;

  /// Date and time when the catalog was last updated.
  final DateTime? lastUpdated;

  /// Heading displayed above the product count.
  final String title;

  /// Creates a catalog header with product count and update information.
  const CatalogHeader({
    super.key,
    required this.productCount,
    required this.total,
    this.lastUpdated,
    this.title = 'Productos',
  });

  // Converts the timestamp to local time and formats it for display.
  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year a las $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.45,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (lastUpdated != null) ...[
                Tooltip(
                  message: 'Última actualización: ${_formatDate(lastUpdated!)}',
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  child: Text(
                    '$productCount de $total',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
