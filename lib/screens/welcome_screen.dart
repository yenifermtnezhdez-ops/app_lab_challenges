import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A marketing-style welcome page that leads into the existing product catalog.
class WelcomeScreen extends StatelessWidget {
  /// Callback that opens the full product catalog.
  final VoidCallback onExploreProducts;

  /// Creates the MarketLab welcome page.
  const WelcomeScreen({super.key, required this.onExploreProducts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardMinHeight = constraints.maxHeight > 40
            ? constraints.maxHeight - 40
            : 0.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: cardMinHeight),
            child: IntrinsicHeight(
              child: Container(
                key: const Key('welcomeHero'),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.promoForest, AppTheme.promoDeepForest],
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -110,
                      top: -105,
                      child: Container(
                        width: 290,
                        height: 290,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -100,
                      bottom: 80,
                      child: Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.035),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Text(
                                'TU ESPACIO PARA DESCUBRIR',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          Text(
                            '¡Bienvenido a\nMarketLab!',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.08,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Descubre productos, explora categorías y '
                            'encuentra algo para tu día a día.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                              height: 1.5,
                            ),
                          ),
                          const Expanded(
                            child: Center(child: _WelcomeIllustration()),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: onExploreProducts,
                              style: FilledButton.styleFrom(
                                foregroundColor: AppTheme.promoForest,
                                backgroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(58),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Explorar productos'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 216,
            height: 216,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFD9F0E8).withValues(alpha: 0.12),
            ),
          ),
          Container(
            width: 164,
            height: 164,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFD9F0E8).withValues(alpha: 0.18),
            ),
          ),
          Transform.rotate(
            angle: -0.06,
            child: Container(
              width: 128,
              height: 142,
              decoration: BoxDecoration(
                color: const Color(0xFFD9F0E8),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: AppTheme.promoForest,
                size: 76,
              ),
            ),
          ),
          Positioned(
            top: 18,
            right: 28,
            child: _IllustrationAccent(
              icon: Icons.auto_awesome_rounded,
              size: 50,
            ),
          ),
          Positioned(
            left: 12,
            bottom: 30,
            child: _IllustrationAccent(icon: Icons.search_rounded, size: 54),
          ),
          Positioned(
            right: 20,
            bottom: 26,
            child: Container(
              width: 13,
              height: 13,
              decoration: const BoxDecoration(
                color: Color(0xFFD9F0E8),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationAccent extends StatelessWidget {
  const _IllustrationAccent({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, color: AppTheme.promoForest, size: 25),
    );
  }
}
