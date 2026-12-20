import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/adaptive_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/storefront_shell.dart';
import '../../core/widgets/tilt_card.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slidesAsync = ref.watch(heroSlidesProvider);
    final collectionsAsync = ref.watch(collectionsProvider);
    final productsAsync = ref.watch(productsProvider);
    final feedbackAsync = ref.watch(feedbackGalleryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Hero Image Slider
        slidesAsync.when(
          data: (slides) => _HomeHeroSlider(slides: slides),
          loading: () => AspectRatio(
            aspectRatio: 1.4,
            child: Container(color: context.colors.imageBg),
          ),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // 2. Shop Collections Grid (9 collections)
        collectionsAsync.when(
          data: (collections) => _HomeCollectionsSection(collections: collections),
          loading: () => const SizedBox(height: 220),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // 3. New Collection Product Grid (8 featured items)
        productsAsync.when(
          data: (products) {
            final newItems = products.where((p) => p.isNewCollection).toList();
            return _HomeNewCollectionSection(products: newItems);
          },
          loading: () => const SizedBox(height: 360),
          error: (_, _) => const SizedBox.shrink(),
        ),

        // 4. Customer Feedback Gallery + Lightbox ("The ByHanshi Love ❤️")
        feedbackAsync.when(
          data: (items) => _HomeFeedbackSection(items: items),
          loading: () => const SizedBox(height: 320),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _HomeHeroSlider extends StatefulWidget {
  const _HomeHeroSlider({required this.slides});

  final List<HeroSlide> slides;

  @override
  State<_HomeHeroSlider> createState() => _HomeHeroSliderState();
}

class _HomeHeroSliderState extends State<_HomeHeroSlider> {
  final PageController _pageCtrl = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final screenH = MediaQuery.sizeOf(context).height;
    final isMobile = context.screenWidth <= Breakpoints.sliderMobile;
    final maxSliderH = screenH * (isMobile ? 0.65 : 0.75);
    final showControls = widget.slides.length > 1;

    return Container(
      color: c.paper,
      width: double.infinity,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxSliderH),
            child: AspectRatio(
              aspectRatio: isMobile ? 1.0 : math.max(1.0, context.screenWidth / maxSliderH),
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: widget.slides.length,
                onPageChanged: (idx) => setState(() => _current = idx),
                itemBuilder: (context, index) {
                  final slide = widget.slides[index];
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => context.go(slide.targetRoute),
                      child: Center(
                        child: AdaptiveImage(
                          path: slide.imagePath,
                          fit: BoxFit.contain,
                          semanticLabel: slide.ariaLabel,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (showControls)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: isMobile ? 6 : 12,
                horizontal: 20,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SliderArrowButton(
                    icon: Icons.chevron_left,
                    onTap: () {
                      final prev = (_current - 1 + widget.slides.length) %
                          widget.slides.length;
                      _pageCtrl.animateToPage(
                        prev,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      );
                    },
                  ),
                  const SizedBox(width: 14),
                  for (var i = 0; i < widget.slides.length; i++)
                    GestureDetector(
                      onTap: () => _pageCtrl.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: AnimatedScale(
                          scale: _current == i ? 1.4 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _current == i
                                  ? c.olive
                                  : c.olive.withValues(alpha: 0.27),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 14),
                  _SliderArrowButton(
                    icon: Icons.chevron_right,
                    onTap: () {
                      final next = (_current + 1) % widget.slides.length;
                      _pageCtrl.animateToPage(
                        next,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SliderArrowButton extends StatelessWidget {
  const _SliderArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xA8FFFFFF),
            border: Border.all(color: c.olive.withValues(alpha: 0.2)),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: c.olive),
        ),
      ),
    );
  }
}

class _HomeCollectionsSection extends StatelessWidget {
  const _HomeCollectionsSection({required this.collections});

  final List<CollectionModel> collections;

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final isNavCollapsed = context.isNavCollapsed;
    final hPad = context.shellHorizontalPadding;

    final cols = isMobile ? 2 : (isTablet ? 3 : 4);
    final rowGap = isMobile ? 28.0 : (isNavCollapsed ? 25.0 : 35.0);
    final colGap = isMobile ? 16.0 : (isNavCollapsed ? 20.0 : 28.0);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: 24,
            bottom: isMobile ? 24 : 40,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth =
                  (constraints.maxWidth - colGap * (cols - 1)) / cols;
              return Wrap(
                spacing: colGap,
                runSpacing: rowGap,
                children: [
                  for (final col in collections)
                    SizedBox(
                      width: itemWidth,
                      child: _CategoryCard(
                        collection: col,
                        aspectRatio: isMobile ? 1 / 1.1 : 1 / 1.06,
                        titleSize: isMobile
                            ? 16
                            : (isNavCollapsed ? 16 : 18),
                      ),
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

class _CategoryCard extends StatefulWidget {
  const _CategoryCard({
    required this.collection,
    required this.aspectRatio,
    required this.titleSize,
  });

  final CollectionModel collection;
  final double aspectRatio;
  final double titleSize;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go('/shop?category=${widget.collection.slug}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TiltCard(
              maxRotateX: 0.14,
              maxRotateY: 0.22,
              enablePointerTracking: false,
              hoverShadowColor: const Color(0x504B2942),
              child: AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: Container(
                  decoration: BoxDecoration(color: c.cream),
                  clipBehavior: Clip.hardEdge,
                  child: AnimatedScale(
                    scale: _hovered ? 1.065 : 1.0,
                    duration: const Duration(milliseconds: 650),
                    curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                    child: AdaptiveImage(
                      path: widget.collection.imagePath,
                      fit: BoxFit.cover,
                      semanticLabel: widget.collection.name,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 17),
            Text(
              widget.collection.name,
              textAlign: TextAlign.center,
              style: ByHanshiTypography.sans(
                size: widget.titleSize,
                weight: FontWeight.w500,
                height: 1.45,
                color: c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeNewCollectionSection extends StatelessWidget {
  const _HomeNewCollectionSection({required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final hPad = context.shellHorizontalPadding;

    final cols = (isMobile || isTablet) ? 2 : 4;
    final rowGap = isMobile ? 34.0 : 44.0;
    final colGap = isMobile ? 16.0 : 28.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 24 : 36,
            bottom: isMobile ? 32 : 48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'New Collection',
                      style: ByHanshiTypography.serif(
                        size: isMobile
                            ? 30
                            : context.clampFluid(38, 0.038, 58),
                        color: c.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  EditorialTextLink(
                    label: 'Shop all',
                    fontSize: isMobile ? 14 : 16,
                    onTap: () => context.go('/shop?sort=newest'),
                  ),
                ],
              ),
              SizedBox(height: isMobile ? 20 : 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth =
                      (constraints.maxWidth - colGap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: colGap,
                    runSpacing: rowGap,
                    children: [
                      for (var i = 0; i < products.length; i++)
                        SizedBox(
                          width: cardWidth,
                          child: ProductCard(
                            product: products[i],
                            revealDelay: Duration(milliseconds: (i % 4) * 70),
                          ),
                        ),
                    ],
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

class _HomeFeedbackSection extends StatefulWidget {
  const _HomeFeedbackSection({required this.items});

  final List<FeedbackItem> items;

  @override
  State<_HomeFeedbackSection> createState() => _HomeFeedbackSectionState();
}

class _HomeFeedbackSectionState extends State<_HomeFeedbackSection> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _openLightbox(int initialIndex) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close customer feedback viewer',
      barrierColor: const Color(0xD9211520),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => _FeedbackLightboxDialog(
        items: widget.items,
        initialIndex: initialIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final isCollapsed = context.isNavCollapsed;
    final hPad = context.shellHorizontalPadding;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 24 : 36,
            bottom: isMobile ? 32 : 48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOMER FEEDBACK',
                      style: ByHanshiTypography.eyebrow(
                        color: c.muted,
                        size: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'The ByHanshi Love ❤️',
                      style: ByHanshiTypography.serif(
                        size: isMobile
                            ? 30
                            : context.clampFluid(30, 0.034, 46),
                        height: 1.2,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "Every home has a story, and we're happy to be a little part of yours. Read what our customers have to say about their ByHanshi experience, from unboxing their favorite pieces to making everyday moments more beautiful.",
                      style: ByHanshiTypography.sans(
                        size: isMobile ? 16 : 17,
                        height: isMobile ? 1.8 : 1.85,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isMobile ? 24 : 30),
              LayoutBuilder(
                builder: (context, constraints) {
                  final gap = isMobile ? 12.0 : 16.0;
                  final tileWidth = isMobile
                      ? constraints.maxWidth * 0.76
                      : isCollapsed
                          ? (constraints.maxWidth - 32) / 3
                          : (constraints.maxWidth - 80) / 6;

                  return SizedBox(
                    height: tileWidth * (16 / 9) + 22,
                    child: Scrollbar(
                      controller: _scrollCtrl,
                      thumbVisibility: !isMobile,
                      child: ListView.separated(
                        controller: _scrollCtrl,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(top: 4, bottom: 18),
                        itemCount: widget.items.length,
                        separatorBuilder: (_, _) => SizedBox(width: gap),
                        itemBuilder: (context, index) {
                          final item = widget.items[index];
                          return SizedBox(
                            width: tileWidth,
                            child: _FeedbackTileCard(
                              item: item,
                              radius: isMobile ? 8 : 10,
                              onTap: () => _openLightbox(index),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              EditorialTextLink(
                label: 'About ByHanshi',
                fontSize: 16,
                onTap: () => context.go('/pages/our-story'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackTileCard extends StatefulWidget {
  const _FeedbackTileCard({
    required this.item,
    required this.radius,
    required this.onTap,
  });

  final FeedbackItem item;
  final double radius;
  final VoidCallback onTap;

  @override
  State<_FeedbackTileCard> createState() => _FeedbackTileCardState();
}

class _FeedbackTileCardState extends State<_FeedbackTileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _hovered
              ? (Matrix4.identity()..translateByDouble(0.0, -3.0, 0.0, 1.0))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? const Color(0x20743B59)
                    : const Color(0x0D743B59),
                blurRadius: _hovered ? 24 : 16,
                offset: Offset(0, _hovered ? 8 : 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: AdaptiveImage(
            path: widget.item.imagePath,
            fit: BoxFit.cover,
            semanticLabel: widget.item.alt,
          ),
        ),
      ),
    );
  }
}

/// Interactive feedback gallery lightbox matching feedback-gallery.js.
class _FeedbackLightboxDialog extends StatefulWidget {
  const _FeedbackLightboxDialog({
    required this.items,
    required this.initialIndex,
  });

  final List<FeedbackItem> items;
  final int initialIndex;

  @override
  State<_FeedbackLightboxDialog> createState() =>
      _FeedbackLightboxDialogState();
}

class _FeedbackLightboxDialogState extends State<_FeedbackLightboxDialog> {
  late int _index = widget.initialIndex;

  void _prev() {
    setState(() {
      _index = (_index - 1 + widget.items.length) % widget.items.length;
    });
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % widget.items.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final current = widget.items[_index];
    final screen = MediaQuery.sizeOf(context);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _prev,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: screen.width - 24,
                maxHeight: screen.height - 24,
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.paper,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      spacing: isMobile ? 6 : 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _LightboxButton(
                          label: 'Previous',
                          compact: isMobile,
                          onTap: widget.items.length > 1 ? _prev : null,
                        ),
                        Text(
                          '${_index + 1} / ${widget.items.length}',
                          style: ByHanshiTypography.sans(
                            size: isMobile ? 12 : 14,
                            color: c.ink,
                          ),
                        ),
                        _LightboxButton(
                          label: 'Next',
                          compact: isMobile,
                          onTap: widget.items.length > 1 ? _next : null,
                        ),
                        _LightboxButton(
                          label: 'Close',
                          compact: isMobile,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: screen.height - 130,
                        maxWidth: math.min(540, screen.width - 56),
                      ),
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 3.5,
                        child: AdaptiveImage(
                          path: current.imagePath,
                          fit: BoxFit.contain,
                          semanticLabel: current.alt,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LightboxButton extends StatelessWidget {
  const _LightboxButton({
    required this.label,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor:
          onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 12,
            vertical: compact ? 7 : 8,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: ByHanshiTypography.sans(
              size: compact ? 12 : 14,
              color: c.ink,
            ),
          ),
        ),
      ),
    );
  }
}
