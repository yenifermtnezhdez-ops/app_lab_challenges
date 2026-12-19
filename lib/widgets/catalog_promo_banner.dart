import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A branded catalog banner with a shortcut to product search.
class CatalogPromoBanner extends StatelessWidget {
  /// URL of a real catalog image used to make the banner more visual.
  final String? imageUrl;

  /// Callback invoked when the user chooses to explore the catalog.
  final VoidCallback onExplore;

  /// Creates the MarketLab catalog promo banner.
  const CatalogPromoBanner({
    super.key,
    required this.imageUrl,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 360;
    final titleWidth = screenWidth * (isCompact ? 0.44 : 0.43);
    final productImageSize = isCompact ? 90.0 : 108.0;
    final bannerColor = theme.brightness == Brightness.light
        ? theme.colorScheme.primary
        : AppTheme.promoForest;

    return Container(
      height: 140,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bannerColor, AppTheme.promoDeepForest],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -34,
            top: -52,
            child: Container(
              width: 198,
              height: 198,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 24,
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 14,
            bottom: 14,
            child: SizedBox(
              width: productImageSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: imageUrl == null || imageUrl!.isEmpty
                      ? Icon(
                          Icons.shopping_bag_rounded,
                          size: 76,
                          color: Colors.white.withValues(alpha: 0.72),
                        )
                      : Image.network(
                          imageUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.shopping_bag_rounded,
                            size: 76,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                isCompact ? 3 : 5,
                14,
                isCompact ? 3 : 5,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MARKETLAB  /  CATÁLOGO',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  SizedBox(height: isCompact ? 2 : 4),
                  SizedBox(
                    width: titleWidth,
                    child: Text(
                      'Descubre algo nuevo',
                      maxLines: 2,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: isCompact ? 17 : 19,
                        height: isCompact ? 1 : 1.08,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(height: isCompact ? 2 : 4),
                  SizedBox(
                    width: titleWidth,
                    child: Text(
                      'Explora productos para ti',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: isCompact ? 11 : null,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: onExplore,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: theme.colorScheme.onSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Explorar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
