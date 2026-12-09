import 'package:flutter/material.dart';

/// Displays the catalog title, product count, and last update timestamp.
class CatalogHeader extends StatelessWidget {
  /// Number of products currently displayed.
  final int productCount;

  /// Total number of products available in the catalog.
  final int total;

  /// Date and time when the catalog was last updated.
  final DateTime? lastUpdated;

  /// Creates a catalog header with product count and update information.
  const CatalogHeader({
    super.key,
    required this.productCount,
    required this.total,
    this.lastUpdated,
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Productos',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$productCount de $total',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (lastUpdated != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.update_rounded,
                  size: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Última actualización: ${_formatDate(lastUpdated!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
