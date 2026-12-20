import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/storefront_shell.dart';
import '../../state/store_providers.dart';

/// Handles `/pages/upcoming-collection` and all `.prose-page` editorial/policy routes
/// (`our-story`, `shipping`, `returns`, `terms`, `privacy`).
class CmsPageView extends ConsumerWidget {
  const CmsPageView({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (slug == 'upcoming-collection') {
      return const _UpcomingCollectionView();
    }

    final c = context.colors;
    final isMobile = context.isMobile;
    final pageAsync = ref.watch(cmsPageProvider(slug));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: EdgeInsets.only(
            left: 25,
            right: 25,
            top: isMobile ? 40 : 60,
            bottom: isMobile ? 60 : 90,
          ),
          child: pageAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (page) {
              if (page == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Page not found',
                      style: ByHanshiTypography.serif(size: 36, color: c.ink),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Return home'),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.eyebrow,
                    style: ByHanshiTypography.eyebrow(color: c.gold, size: 12),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    page.title,
                    style: ByHanshiTypography.serif(
                      size: isMobile ? 36 : 47,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    page.content,
                    style: ByHanshiTypography.sans(
                      size: isMobile ? 15 : 16,
                      height: 2.0,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(height: 36),
                  EditorialTextLink(
                    label: 'Explore all collections',
                    onTap: () => context.go('/shop'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _UpcomingCollectionView extends ConsumerWidget {
  const _UpcomingCollectionView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final pageAsync = ref.watch(cmsPageProvider('upcoming-collection'));
    final productsAsync = ref.watch(productsProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 28 : 44,
            bottom: isMobile ? 40 : 64,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COMING SOON',
                      style: ByHanshiTypography.eyebrow(
                        color: c.gold,
                        size: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      pageAsync.valueOrNull?.title ?? 'Upcoming Collection',
                      style: ByHanshiTypography.serif(
                        size: isMobile
                            ? 32
                            : context.clampFluid(32, 0.04, 54),
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      pageAsync.valueOrNull?.content ??
                          'A quiet preview of our upcoming small-batch ceramic drops.',
                      style: ByHanshiTypography.sans(
                        size: isMobile ? 16 : 17,
                        height: 1.8,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isMobile ? 26 : 36),
              productsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (all) {
                  final upcoming = all.where((p) => p.isUpcoming).toList();
                  if (upcoming.isEmpty) {
                    return Text(
                      'New drops are being curated right now. Check back soon!',
                      style: ByHanshiTypography.sans(
                        size: 16,
                        color: c.muted,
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
                        runSpacing: 32,
                        children: [
                          for (final item in upcoming)
                            SizedBox(
                              width: w,
                              child: ProductCard(product: item),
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
