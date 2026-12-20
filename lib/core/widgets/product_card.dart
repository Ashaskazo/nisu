import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';
import '../constants/app_assets.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import 'adaptive_image.dart';
import 'fly_to_bag_overlay.dart';
import 'reveal_on_scroll.dart';
import 'tilt_card.dart';

/// Exact pixel-for-pixel replica of `<article class="product-card">` in website.html + editorial.css.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.revealDelay = Duration.zero,
  });

  final ProductModel product;
  final Duration revealDelay;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  final GlobalKey _imageKey = GlobalKey();
  bool _hovered = false;
  bool _addHovered = false;
  bool _heartHovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final favs = ref.watch(favouritesProvider);
    final isSaved = favs.contains(widget.product.slug);
    final hasAlt = widget.product.alternateImage != null;

    return RevealOnScroll(
      delay: widget.revealDelay,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => context.push('/products/${widget.product.slug}'),
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image + Floating Heart Button + 3D Tilt
              TiltCard(
                maxRotateX: 0.24,
                maxRotateY: 0.31,
                child: AspectRatio(
                  aspectRatio: 1 / 1.14,
                  child: Container(
                    key: _imageKey,
                    color: c.imageBg,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: AnimatedScale(
                            scale: _hovered ? 1.04 : 1.0,
                            duration: const Duration(milliseconds: 700),
                            curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                AdaptiveImage(
                                  path: widget.product.primaryImage,
                                  fit: BoxFit.cover,
                                  semanticLabel: widget.product.title,
                                ),
                                if (hasAlt)
                                  AnimatedOpacity(
                                    opacity: _hovered ? 1.0 : 0.0,
                                    duration:
                                        const Duration(milliseconds: 600),
                                    child: AdaptiveImage(
                                      path: widget.product.alternateImage!,
                                      fit: BoxFit.cover,
                                      semanticLabel:
                                          'Another view of ${widget.product.title}',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // Floating Heart Favourite Button (top: 8px, right: 8px, 36x36 circle)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: MouseRegion(
                            onEnter: (_) =>
                                setState(() => _heartHovered = true),
                            onExit: (_) =>
                                setState(() => _heartHovered = false),
                            child: Semantics(
                              button: true,
                              label: isSaved
                                  ? 'Remove ${widget.product.title} from favourites'
                                  : 'Save ${widget.product.title} to favourites',
                              child: GestureDetector(
                                onTap: () {
                                  ref.read(favouritesProvider.notifier).toggle(
                                        widget.product.slug,
                                        productTitle: widget.product.title,
                                      );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 36,
                                  height: 36,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _heartHovered
                                        ? const Color(0xFFF6E1EB)
                                        : const Color(0xF2FFF9FC),
                                    border: Border.all(color: c.line),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x143C1E2D),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: SvgPicture.string(
                                    AppAssets.iconHeart(filled: isSaved),
                                    colorFilter: ColorFilter.mode(
                                      c.olive,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Stock urgency line (exact match to `.product-stock-left`)
              if (widget.product.showStockLeft && widget.product.stock > 0) ...[
                SizedBox(height: isMobile ? 8 : 10),
                Text(
                  'Stock left: ${widget.product.stock}',
                  style: ByHanshiTypography.sans(
                    size: isMobile ? 12 : 13,
                    weight: FontWeight.w600,
                    height: 1.5,
                    color: c.olive,
                  ),
                ),
              ],

              // Full-width "Add to cart" CTA row (exact match to `.product-card-buy-row`)
              if (!widget.product.isUpcoming) ...[
                SizedBox(
                  height: (widget.product.showStockLeft &&
                          widget.product.stock > 0)
                      ? (isMobile ? 8 : 8)
                      : (isMobile ? 10 : 12),
                ),
                MouseRegion(
                  onEnter: (_) => setState(() => _addHovered = true),
                  onExit: (_) => setState(() => _addHovered = false),
                  child: GestureDetector(
                    onTap: widget.product.inStock
                        ? () async {
                            FlyToBagOverlay.fly(
                              context: context,
                              sourceKey: _imageKey,
                              imagePath: widget.product.primaryImage,
                            );
                            await ref
                                .read(cartProvider.notifier)
                                .addProduct(widget.product);
                          }
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: isMobile ? 4 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: widget.product.inStock
                            ? (_addHovered ? c.buttonAddHover : c.olive)
                            : Colors.transparent,
                        border: Border.all(
                          color: widget.product.inStock ? c.olive : c.line,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.product.inStock ? 'Add to cart' : 'Sold out',
                        style: ByHanshiTypography.sans(
                          size: isMobile ? 12 : 14,
                          weight: FontWeight.w600,
                          height: 1.4,
                          color: widget.product.inStock
                              ? Colors.white
                              : c.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              // Product Meta: Category + Title + Price Row (exact match to `.product-meta`)
              SizedBox(height: isMobile ? 14 : 14),
              Text(
                widget.product.categoryName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ByHanshiTypography.sans(
                  size: isMobile ? 11 : 12,
                  letterSpacing: isMobile ? 0 : 0.66,
                  color: c.muted,
                ),
              ),
              SizedBox(height: isMobile ? 6 : 9),
              Text(
                widget.product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ByHanshiTypography.sans(
                  size: isMobile ? 15 : 18,
                  weight: FontWeight.w500,
                  height: isMobile ? 1.5 : 1.45,
                  color: c.ink,
                ),
              ),
              SizedBox(height: isMobile ? 8 : 13),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    Formatters.inr(widget.product.priceInr),
                    style: ByHanshiTypography.sans(
                      size: isMobile ? 17 : 18,
                      weight: FontWeight.w500,
                      color: c.ink,
                    ),
                  ),
                  if (widget.product.compareAtInr != null &&
                      widget.product.compareAtInr! > widget.product.priceInr)
                    Text(
                      Formatters.inr(widget.product.compareAtInr!),
                      style: ByHanshiTypography.sans(
                        size: isMobile ? 12 : 14,
                        color: c.muted,
                      ).copyWith(decoration: TextDecoration.lineThrough),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
