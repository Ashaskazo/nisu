import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/brand_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/adaptive_image.dart';
import '../../core/widgets/fly_to_bag_overlay.dart';
import '../../core/widgets/product_card.dart';
import '../../state/store_providers.dart';

/// Exact replica of `.product-detail` from store.css, editorial.css, and store.js
/// including hover zoom, 3D Y-axis flip thumbnail switching, variant dropdown,
/// quantity stepper, Add to bag fly animation, Save heart, and details accordions.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey _mainGalleryKey = GlobalKey();

  int _selectedImageIndex = 0;
  int _selectedVariantIndex = 0;
  int _quantity = 1;
  bool _mainHovered = false;

  late final AnimationController _flipCtrl;

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slug != widget.slug) {
      _selectedImageIndex = 0;
      _selectedVariantIndex = 0;
      _quantity = 1;
    }
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectImage(int idx) async {
    if (idx == _selectedImageIndex) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _selectedImageIndex = idx);
      return;
    }
    await _flipCtrl.animateTo(
      0.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeIn,
    );
    if (!mounted) return;
    setState(() => _selectedImageIndex = idx);
    await _flipCtrl.animateTo(
      1.0,
      duration: const Duration(milliseconds: 340),
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isTablet = context.screenWidth <= Breakpoints.tablet;
    final productsAsync = ref.watch(productsProvider);
    final favs = ref.watch(favouritesProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 22 : 30,
            bottom: isMobile ? 44 : 70,
          ),
          child: productsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Unable to load product: $e'),
            data: (products) {
              final product =
                  products.where((p) => p.slug == widget.slug).firstOrNull;
              if (product == null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Column(
                    children: [
                      Text(
                        'Piece not found',
                        style: ByHanshiTypography.serif(size: 36, color: c.ink),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.go('/shop'),
                        child: const Text('Return to Shop'),
                      ),
                    ],
                  ),
                );
              }

              final activeVariant = product.variants.isNotEmpty
                  ? product.variants[_selectedVariantIndex.clamp(
                      0,
                      product.variants.length - 1,
                    )]
                  : null;
              final activePrice = activeVariant?.priceInr ?? product.priceInr;
              final activeCompareAt =
                  activeVariant?.compareAtInr ?? product.compareAtInr;
              final activeStock = activeVariant?.stock ?? product.stock;
              final maxQty =
                  math.min(BrandConstants.maxItemQuantity, activeStock);
              final isSaved = favs.contains(product.slug);

              final related = products
                  .where((p) =>
                      !p.isUpcoming &&
                      p.slug != product.slug &&
                      p.categorySlug == product.categorySlug)
                  .take(4)
                  .toList();

              final galleryColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MouseRegion(
                    onEnter: (_) => setState(() => _mainHovered = true),
                    onExit: (_) => setState(() => _mainHovered = false),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        key: _mainGalleryKey,
                        decoration: BoxDecoration(color: c.imageBg),
                        clipBehavior: Clip.hardEdge,
                        child: AnimatedBuilder(
                          animation: _flipCtrl,
                          builder: (context, child) {
                            final angle = (1 - _flipCtrl.value) * 1.25;
                            final matrix = Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(angle);
                            return Opacity(
                              opacity: _flipCtrl.value.clamp(0.0, 1.0),
                              child: Transform(
                                transform: matrix,
                                alignment: Alignment.center,
                                child: child,
                              ),
                            );
                          },
                          child: AnimatedScale(
                            scale: _mainHovered ? 1.1 : 1.0,
                            duration: const Duration(milliseconds: 700),
                            curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                            child: AdaptiveImage(
                              path: product.images[
                                  _selectedImageIndex.clamp(
                                    0,
                                    product.images.length - 1,
                                  )],
                              fit: BoxFit.cover,
                              semanticLabel: product.title,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (product.images.length > 1) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < product.images.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => _selectImage(i),
                                  child: Opacity(
                                    opacity: i == _selectedImageIndex ? 1.0 : 0.6,
                                    child: Container(
                                      width: 75,
                                      height: 75,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: i == _selectedImageIndex
                                              ? c.ink
                                              : c.line,
                                          width:
                                              i == _selectedImageIndex ? 1.5 : 1,
                                        ),
                                      ),
                                      child: AdaptiveImage(
                                        path: product.images[i],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              );

              final copyColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.categoryName.toUpperCase(),
                    style: ByHanshiTypography.eyebrow(
                      color: c.gold,
                      size: isMobile ? 10 : 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    product.title,
                    style: ByHanshiTypography.serif(
                      size: isMobile
                          ? 34
                          : context.clampFluid(34, 0.033, 50),
                      height: 1.22,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        Formatters.inr(activePrice),
                        style: ByHanshiTypography.sans(
                          size: isMobile ? 26 : 30,
                          weight: FontWeight.w500,
                          color: c.ink,
                        ),
                      ),
                      if (activeCompareAt != null &&
                          activeCompareAt > activePrice)
                        Text(
                          Formatters.inr(activeCompareAt),
                          style: ByHanshiTypography.sans(
                            size: 16,
                            color: c.muted,
                          ).copyWith(decoration: TextDecoration.lineThrough),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.isUpcoming
                        ? 'Upcoming collection drop · Join WhatsApp for early access'
                        : 'Inclusive of all taxes · Free shipping from ₹999',
                    style: ByHanshiTypography.sans(size: 14, color: c.muted),
                  ),
                  if (activeStock > 0 && activeStock <= 10) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Stock left: $activeStock',
                      style: ByHanshiTypography.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: c.olive,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    product.description,
                    style: ByHanshiTypography.sans(
                      size: isMobile ? 16 : 17,
                      height: 1.85,
                      color: c.muted,
                    ),
                  ),

                  // Variant selector (`[data-variant]`)
                  if (product.variants.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Option',
                      style: ByHanshiTypography.sans(
                        size: 15,
                        weight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedVariantIndex,
                      dropdownColor: c.paper,
                      items: [
                        for (var i = 0; i < product.variants.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(
                              '${product.variants[i].label} — ${Formatters.inr(product.variants[i].priceInr)}',
                            ),
                          ),
                      ],
                      onChanged: (idx) {
                        if (idx == null) return;
                        setState(() {
                          _selectedVariantIndex = idx;
                          _quantity = 1;
                        });
                      },
                    ),
                  ],

                  // Quantity + Add to bag + Save heart
                  if (!product.isUpcoming) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Quantity',
                      style: ByHanshiTypography.sans(
                        size: 16,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          height: 52,
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: c.line),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 34,
                                child: IconButton(
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 16),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    '$_quantity',
                                    style: ByHanshiTypography.sans(
                                      size: 16,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 34,
                                child: IconButton(
                                  onPressed: _quantity < maxQty
                                      ? () => setState(() => _quantity++)
                                      : null,
                                  icon: const Icon(Icons.add, size: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: activeStock > 0
                                  ? () async {
                                      FlyToBagOverlay.fly(
                                        context: context,
                                        sourceKey: _mainGalleryKey,
                                        imagePath: product.primaryImage,
                                      );
                                      await ref
                                          .read(cartProvider.notifier)
                                          .addProduct(
                                            product,
                                            variant: activeVariant,
                                            quantity: _quantity,
                                          );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(0),
                                ),
                              ),
                              child: Text(
                                activeStock > 0 ? 'Add to bag' : 'Sold out',
                                style: ByHanshiTypography.sans(
                                  size: 16,
                                  weight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 18),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => ref
                          .read(favouritesProvider.notifier)
                          .toggle(product.slug, productTitle: product.title),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.string(
                            AppAssets.iconHeart(filled: isSaved),
                            width: 19,
                            height: 19,
                            colorFilter:
                                ColorFilter.mode(c.olive, BlendMode.srcIn),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isSaved
                                ? 'Saved in favourites'
                                : 'Save to favourites',
                            style: ByHanshiTypography.sans(
                              size: 16,
                              weight:
                                  isSaved ? FontWeight.w600 : FontWeight.w400,
                              color: isSaved ? c.olive : c.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Delivery info strip
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: c.line),
                        bottom: BorderSide(color: c.line),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.string(
                          AppAssets.iconTruck,
                          width: 22,
                          height: 22,
                          colorFilter:
                              ColorFilter.mode(c.gold, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Free shipping across India on ₹999+',
                                style: ByHanshiTypography.sans(
                                  size: 16,
                                  weight: FontWeight.w500,
                                  color: c.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Delivered in 3–6 business days with cushioned ceramic protection.',
                                style: ByHanshiTypography.sans(
                                  size: 14,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Expandable `<details>` accordions
                  _DetailAccordion(
                    title: 'Dimensions & Material',
                    body: product.dimensions,
                  ),
                  _DetailAccordion(
                    title: 'Care Instructions',
                    body: product.careNotes,
                  ),
                  _DetailAccordion(
                    title: 'Shipping & Returns',
                    body: product.shippingNotes,
                  ),
                ],
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Breadcrumbs
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/'),
                        child: Text(
                          'Home',
                          style:
                              ByHanshiTypography.sans(size: 14, color: c.muted),
                        ),
                      ),
                      Text('/',
                          style:
                              ByHanshiTypography.sans(size: 14, color: c.muted)),
                      GestureDetector(
                        onTap: () =>
                            context.go('/shop?category=${product.categorySlug}'),
                        child: Text(
                          product.categoryName,
                          style:
                              ByHanshiTypography.sans(size: 14, color: c.muted),
                        ),
                      ),
                      Text('/',
                          style:
                              ByHanshiTypography.sans(size: 14, color: c.muted)),
                      Text(
                        product.title,
                        style: ByHanshiTypography.sans(size: 14, color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (isTablet)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        galleryColumn,
                        const SizedBox(height: 32),
                        copyColumn,
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 11, child: galleryColumn),
                        SizedBox(width: context.screenWidth * 0.06),
                        Expanded(flex: 10, child: copyColumn),
                      ],
                    ),

                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 64),
                    Text(
                      'You may also love',
                      style: ByHanshiTypography.serif(
                        size: isMobile ? 28 : 38,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = isTablet ? 2 : 4;
                        final gap = isMobile ? 16.0 : 28.0;
                        final w = (constraints.maxWidth - gap * (cols - 1)) /
                            cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: 32,
                          children: [
                            for (final p in related)
                              SizedBox(
                                width: w,
                                child: ProductCard(product: p),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailAccordion extends StatefulWidget {
  const _DetailAccordion({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_DetailAccordion> createState() => _DetailAccordionState();
}

class _DetailAccordionState extends State<_DetailAccordion> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => setState(() => _open = !_open),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.title,
                      style: ByHanshiTypography.sans(size: 16, color: c.ink),
                    ),
                    Text(
                      _open ? '−' : '+',
                      style: ByHanshiTypography.sans(size: 18, color: c.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                widget.body,
                style: ByHanshiTypography.sans(
                  size: 16,
                  height: 1.8,
                  color: c.muted,
                ),
              ),
            ),
            crossFadeState:
                _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
