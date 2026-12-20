import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/product_card.dart';
import '../../state/store_providers.dart';

/// Matches `.customer-favourites` page from editorial.css.
class FavouritesPage extends ConsumerWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final favSlugs = ref.watch(favouritesProvider);
    final productsAsync = ref.watch(productsProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 26 : 40,
            bottom: 64,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: isMobile
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SAVED PIECES',
                        style: ByHanshiTypography.eyebrow(
                          color: c.gold,
                          size: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your Favourites',
                        style: ByHanshiTypography.serif(
                          size: isMobile
                              ? 32
                              : context.clampFluid(32, 0.04, 48),
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${favSlugs.length} ${favSlugs.length == 1 ? 'piece' : 'pieces'} saved',
                        style:
                            ByHanshiTypography.sans(size: 15, color: c.muted),
                      ),
                    ],
                  ),
                  if (isMobile) const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => context.go('/shop'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: c.line),
                      foregroundColor: c.ink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    child: const Text('Explore collection'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              productsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Text('Error loading favourites: $e'),
                data: (all) {
                  final saved =
                      all.where((p) => favSlugs.contains(p.slug)).toList();
                  if (saved.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 64,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.line),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'No favourites saved yet',
                            textAlign: TextAlign.center,
                            style: ByHanshiTypography.serif(
                              size: 30,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Tap the heart on any ceramic piece while browsing to keep it here for later.',
                            textAlign: TextAlign.center,
                            style: ByHanshiTypography.sans(
                              size: 16,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => context.go('/shop'),
                            child: const Text('Browse Shop'),
                          ),
                        ],
                      ),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = (isMobile || isTablet) ? 2 : 4;
                      final gap = isMobile ? 16.0 : 28.0;
                      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: isMobile ? 34 : 44,
                        children: [
                          for (final p in saved)
                            SizedBox(
                              width: w,
                              child: ProductCard(product: p),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
