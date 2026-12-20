import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../data/seed/byhanshi_seed.dart';
import '../../state/store_providers.dart';
import '../constants/app_assets.dart';
import '../constants/brand_constants.dart';
import '../utils/responsive.dart';
import 'adaptive_image.dart';
import 'fly_to_bag_overlay.dart';

/// Shared storefront layout wrapper:
/// 1. Continuous Shipping Announcement Marquee
/// 2. Sticky Frosted-Blur Header (`18px`) + Expandable Mobile Nav Drawer + Search Dialog
/// 3. Page Body Content
/// 4. Connected Footer (Instagram, Help Card, Botanical Assurances, 6 Payment Badges, Legal, Signature)
/// 5. Bottom-Center Toast Overlay
class StorefrontShell extends ConsumerStatefulWidget {
  const StorefrontShell({
    super.key,
    required this.child,
    this.currentPath = '/',
  });

  final Widget child;
  final String currentPath;

  @override
  ConsumerState<StorefrontShell> createState() => _StorefrontShellState();
}

class _StorefrontShellState extends ConsumerState<StorefrontShell> {
  bool _mobileMenuOpen = false;

  @override
  void didUpdateWidget(covariant StorefrontShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPath != widget.currentPath && _mobileMenuOpen) {
      _mobileMenuOpen = false;
    }
  }

  Future<void> _openSearchDialog() async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close search',
      barrierColor: const Color(0xAA182A20),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) => const _SearchCollectionDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final toast = ref.watch(toastProvider);

    return Scaffold(
      backgroundColor: c.paper,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 1. Marquee Announcement Bar
              const SliverToBoxAdapter(child: _AnnouncementMarquee()),

              // 2. Sticky Frosted Glass Header
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyHeaderDelegate(
                  height: _headerHeight(context),
                  child: _StoreHeader(
                    currentPath: widget.currentPath,
                    mobileMenuOpen: _mobileMenuOpen,
                    onToggleMenu: () =>
                        setState(() => _mobileMenuOpen = !_mobileMenuOpen),
                    onOpenSearch: _openSearchDialog,
                  ),
                ),
              ),

              // 2b. Mobile / Tablet Dropdown Navigation Drawer (<=1100px)
              if (_mobileMenuOpen && context.isNavCollapsed)
                SliverToBoxAdapter(
                  child: _MobileNavDrawer(
                    currentPath: widget.currentPath,
                    onNavigate: () => setState(() => _mobileMenuOpen = false),
                  ),
                ),

              // 3. Main Page Content
              SliverToBoxAdapter(child: widget.child),

              // 4. Connected Footer
              const SliverToBoxAdapter(child: _ConnectedFooter()),
            ],
          ),

          // 5. Bottom-Center Toast (`.toast.visible`)
          Positioned(
            left: 20,
            right: 20,
            bottom: 25,
            child: IgnorePointer(
              child: Center(
                child: AnimatedSlide(
                  offset: toast != null ? Offset.zero : const Offset(0, 0.35),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  child: AnimatedOpacity(
                    opacity: toast != null ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 260),
                    child: toast == null
                        ? const SizedBox.shrink()
                        : Container(
                            constraints: const BoxConstraints(maxWidth: 520),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 15,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFF3C2636),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 35,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Text(
                              toast.message,
                              textAlign: TextAlign.center,
                              style: ByHanshiTypography.sans(
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _headerHeight(BuildContext context) {
    final w = context.screenWidth;
    if (w <= Breakpoints.mobile) return 96;
    if (w <= Breakpoints.navCollapse) return 90;
    return 100;
  }
}

/// Seamless horizontal shipping marquee matching `.announcement-scroll`.
class _AnnouncementMarquee extends StatefulWidget {
  const _AnnouncementMarquee();

  @override
  State<_AnnouncementMarquee> createState() => _AnnouncementMarqueeState();
}

class _AnnouncementMarqueeState extends State<_AnnouncementMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final height = isMobile ? 34.0 : 38.0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final group = Padding(
      padding: EdgeInsets.only(right: isMobile ? 28 : 38),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            BrandConstants.announcementPrimary,
            style: ByHanshiTypography.sans(
              size: isMobile ? 12 : 13,
              color: const Color(0xFFFFF7FA),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 19),
            child: Text(
              '•',
              style: ByHanshiTypography.sans(
                size: 10,
                color: const Color(0xB3FFF7FA),
              ),
            ),
          ),
          Text(
            BrandConstants.announcementSecondary,
            style: ByHanshiTypography.sans(
              size: isMobile ? 12 : 13,
              color: const Color(0xFFFFF7FA),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: isMobile ? 14 : 19),
            child: Text(
              '•',
              style: ByHanshiTypography.sans(
                size: 10,
                color: const Color(0xB3FFF7FA),
              ),
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        _hovered = true;
        _controller.stop();
      },
      onExit: (_) {
        _hovered = false;
        if (!reduceMotion) _controller.repeat();
      },
      child: GestureDetector(
        onTap: () => context.go('/shop'),
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(color: c.olive),
          clipBehavior: Clip.hardEdge,
          alignment: Alignment.centerLeft,
          child: reduceMotion
              ? Center(child: group)
              : AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    if (_hovered && _controller.isAnimating) {
                      _controller.stop();
                    }
                    return FractionalTranslation(
                      translation: Offset(-_controller.value * 0.5, 0),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [group, group, group, group, group, group],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  _StickyHeaderDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}

class _StoreHeader extends ConsumerStatefulWidget {
  const _StoreHeader({
    required this.currentPath,
    required this.mobileMenuOpen,
    required this.onToggleMenu,
    required this.onOpenSearch,
  });

  final String currentPath;
  final bool mobileMenuOpen;
  final VoidCallback onToggleMenu;
  final VoidCallback onOpenSearch;

  @override
  ConsumerState<_StoreHeader> createState() => _StoreHeaderState();
}

class _StoreHeaderState extends ConsumerState<_StoreHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bagBounceCtrl;

  @override
  void initState() {
    super.initState();
    _bagBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _bagBounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bagCount = ref.watch(cartProvider.select((s) => s.totalCount));
    final user = ref.watch(authProvider).valueOrNull;
    final isCollapsed = context.isNavCollapsed;
    final isMobile = context.isMobile;
    final hPad = isMobile ? 10.0 : context.shellHorizontalPadding;

    ref.listen<int>(bagBounceTickProvider, (prev, next) {
      if (prev != null && next > prev && !MediaQuery.disableAnimationsOf(context)) {
        _bagBounceCtrl.forward(from: 0);
      }
    });

    final brandLockup = GestureDetector(
      onTap: () => context.go('/'),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: AdaptiveImage(
                path: AppAssets.brandLogo,
                width: isMobile
                    ? context.clampFluid(40, 0.12, 52)
                    : (isCollapsed ? 40 : 48),
                height: isMobile
                    ? context.clampFluid(40, 0.12, 52)
                    : (isCollapsed ? 40 : 48),
                fit: BoxFit.contain,
                semanticLabel: 'By Hanshi',
              ),
            ),
            SizedBox(width: isMobile ? 6 : (isCollapsed ? 9 : 12)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  BrandConstants.brandName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ByHanshiTypography.serif(
                    size: isMobile
                        ? context.clampFluid(22, 0.068, 32)
                        : (isCollapsed ? 35 : 38),
                    weight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -0.95,
                    color: c.ink,
                  ),
                ),
                SizedBox(height: isMobile ? 3 : 4),
                Text(
                  BrandConstants.tagline,
                  maxLines: 1,
                  style: ByHanshiTypography.sans(
                    size: isMobile ? 8 : 10,
                    weight: FontWeight.w700,
                    height: 1.3,
                    letterSpacing: isMobile ? 0.35 : 1.3,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final leftControls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCollapsed)
          _HeaderIconButton(
            svg: widget.mobileMenuOpen ? AppAssets.iconClose : AppAssets.iconMenu,
            semanticLabel:
                widget.mobileMenuOpen ? 'Close navigation' : 'Open navigation',
            onTap: widget.onToggleMenu,
            compact: isMobile,
          ),
        _HeaderIconButton(
          svg: AppAssets.iconSearch,
          semanticLabel: 'Search products',
          onTap: widget.onOpenSearch,
          compact: isMobile,
        ),
      ],
    );

    final rightControls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeaderIconButton(
          svg: AppAssets.iconUser,
          semanticLabel:
              user != null ? 'My Account' : 'Sign in or create account',
          onTap: () => context.go(user != null ? '/account' : '/login'),
          compact: isMobile,
        ),
        AnimatedBuilder(
          animation: _bagBounceCtrl,
          builder: (context, child) {
            final t = _bagBounceCtrl.value;
            final scale = t == 0
                ? 1.0
                : (t < 0.4 ? 1.0 + 0.28 * (t / 0.4) : 1.28 - 0.28 * ((t - 0.4) / 0.6));
            final angle = t == 0 ? 0.0 : (t < 0.4 ? -0.14 * (t / 0.4) : -0.14 * (1 - (t - 0.4) / 0.6));
            return Transform.rotate(
              angle: angle,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _HeaderIconButton(
                key: headerBagIconKey,
                svg: AppAssets.iconBag,
                semanticLabel: 'Shopping bag ($bagCount items)',
                onTap: () => context.go('/bag'),
                compact: isMobile,
              ),
              Positioned(
                right: 2,
                top: 2,
                child: IgnorePointer(
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: c.ink,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$bagCount',
                      style: ByHanshiTypography.sans(
                        size: 9,
                        weight: FontWeight.w600,
                        height: 1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xF5FFF0F5),
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: isCollapsed
                  ? Row(
                      children: [
                        SizedBox(
                          width: isMobile ? 68 : 88,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: leftControls,
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: brandLockup,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: isMobile ? 68 : 88,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: rightControls,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        leftControls,
                        const SizedBox(width: 12),
                        brandLockup,
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _DesktopNavLinks(
                                currentPath: widget.currentPath,
                              ),
                            ),
                          ),
                        ),
                        rightControls,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  const _HeaderIconButton({
    super.key,
    required this.svg,
    required this.semanticLabel,
    required this.onTap,
    this.compact = false,
  });

  final String svg;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        label: widget.semanticLabel,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: widget.compact ? 32 : 44,
            height: widget.compact ? 38 : 44,
            padding: EdgeInsets.all(widget.compact ? 5 : 9),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered ? const Color(0xFFF0DCE6) : Colors.transparent,
            ),
            child: SvgPicture.string(
              widget.svg,
              colorFilter: ColorFilter.mode(c.ink, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavLinks extends StatelessWidget {
  const _DesktopNavLinks({required this.currentPath});

  final String currentPath;

  static const _links = [
    (label: 'Shop all', route: '/shop'),
    (label: 'Upcoming collection', route: '/pages/upcoming-collection'),
    (label: 'Our story', route: '/pages/our-story'),
    (label: 'Bulk orders', route: '/bulk-orders'),
    (label: 'Favourites', route: '/favourites'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _links.length; i++) ...[
          if (i > 0) const SizedBox(width: 27),
          _NavUnderlineLink(
            label: _links[i].label,
            route: _links[i].route,
            isActive: currentPath == _links[i].route,
          ),
        ],
      ],
    );
  }
}

class _NavUnderlineLink extends StatefulWidget {
  const _NavUnderlineLink({
    required this.label,
    required this.route,
    required this.isActive,
  });

  final String label;
  final String route;
  final bool isActive;

  @override
  State<_NavUnderlineLink> createState() => _NavUnderlineLinkState();
}

class _NavUnderlineLinkState extends State<_NavUnderlineLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final showLine = _hovered || widget.isActive;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.route),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: ByHanshiTypography.sans(size: 16, color: c.ink),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              height: 1.5,
              width: showLine ? 44 : 0,
              color: c.gold,
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileNavDrawer extends ConsumerWidget {
  const _MobileNavDrawer({
    required this.currentPath,
    required this.onNavigate,
  });

  final String currentPath;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final user = ref.watch(authProvider).valueOrNull;
    final items = [
      (label: 'Shop all', route: '/shop'),
      (label: 'Upcoming collection', route: '/pages/upcoming-collection'),
      (label: 'Our story', route: '/pages/our-story'),
      (label: 'Bulk orders', route: '/bulk-orders'),
      (
        label: user != null ? 'My Account' : 'Sign in / Register',
        route: user != null ? '/account' : '/login',
      ),
      (label: 'Favourites', route: '/favourites'),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.shellHorizontalPadding,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: c.paper,
        border: Border(bottom: BorderSide(color: c.line)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            GestureDetector(
              onTap: () {
                onNavigate();
                context.go(items[i].route);
              },
              child: Text(
                items[i].label,
                style: ByHanshiTypography.sans(
                  size: 16,
                  weight: currentPath == items[i].route
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: currentPath == items[i].route ? c.olive : c.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Search dialog mirroring `<dialog class="search-dialog">` in website.html.
class _SearchCollectionDialog extends StatefulWidget {
  const _SearchCollectionDialog();

  @override
  State<_SearchCollectionDialog> createState() =>
      _SearchCollectionDialogState();
}

class _SearchCollectionDialogState extends State<_SearchCollectionDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final q = _ctrl.text.trim();
    Navigator.of(context).pop();
    if (q.isEmpty) {
      context.go('/shop');
    } else {
      context.go('/shop?q=${Uri.encodeQueryComponent(q)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: context.screenWidth < 690
              ? context.screenWidth * 0.94
              : 650,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: c.paper,
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D000000),
                blurRadius: 70,
                offset: Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SEARCH THE COLLECTION',
                    style: ByHanshiTypography.eyebrow(color: c.muted, size: 12),
                  ),
                  _HeaderIconButton(
                    svg: AppAssets.iconClose,
                    semanticLabel: 'Close search',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'What are you looking for?',
                style: ByHanshiTypography.serif(size: 30, color: c.ink),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.ink)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        autofocus: true,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                          hintText: 'Search mugs, bowls, dinner sets…',
                          hintStyle: ByHanshiTypography.sans(
                            size: 16,
                            color: const Color(0xFF856E7A),
                          ),
                        ),
                        style: ByHanshiTypography.sans(size: 16, color: c.ink),
                      ),
                    ),
                    _HeaderIconButton(
                      svg: AppAssets.iconArrowRight,
                      semanticLabel: 'Search',
                      onTap: _submit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Explore our collections',
                style: ByHanshiTypography.sans(size: 15, color: c.muted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final col in ByHanshiSeed.collections)
                    _CollectionSearchChip(
                      label: col.name,
                      onTap: () {
                        Navigator.of(context).pop();
                        context.go('/shop?category=${col.slug}');
                      },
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

class _CollectionSearchChip extends StatefulWidget {
  const _CollectionSearchChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_CollectionSearchChip> createState() => _CollectionSearchChipState();
}

class _CollectionSearchChipState extends State<_CollectionSearchChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? c.cream : Colors.transparent,
            border: Border.all(
              color: _hovered ? const Color(0xFFC49AAD) : c.line,
            ),
          ),
          child: Text(
            widget.label,
            style: ByHanshiTypography.sans(size: 13, color: c.ink),
          ),
        ),
      ),
    );
  }
}

/// Exact replica of `<footer class="connected-footer">` from website.html + editorial.css.
class _ConnectedFooter extends StatelessWidget {
  const _ConnectedFooter();

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDesktop = context.isFooterDesktop;
    final isMobile = context.isMobile;
    final hPad = isMobile ? 18.0 : context.shellHorizontalPadding;

    final connectBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STAY CONNECTED',
          style: ByHanshiTypography.sans(
            size: isDesktop ? 16 : (isMobile ? 14 : 18),
            weight: FontWeight.w800,
            letterSpacing: 1.9,
            color: c.footerAccent,
          ),
        ),
        SizedBox(height: isDesktop ? 10 : 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 500 : 840),
          child: Text(
            'Follow us for daily inspiration, new launches and behind the scenes.',
            style: ByHanshiTypography.sans(
              size: isDesktop ? 16 : (isMobile ? 15 : 18),
              height: 1.55,
              color: c.footerCopy,
            ),
          ),
        ),
        SizedBox(height: isDesktop ? 18 : 24),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => _launch(BrandConstants.instagramUrl),
            child: Container(
              width: isDesktop || isMobile ? 44 : 54,
              height: isDesktop || isMobile ? 44 : 54,
              decoration: const BoxDecoration(
                color: Color(0xFFF2E3EE),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x07752B73),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: SvgPicture.string(
                AppAssets.iconInstagram,
                width: isDesktop || isMobile ? 22 : 25,
                height: isDesktop || isMobile ? 22 : 25,
                colorFilter: ColorFilter.mode(c.footerAccent, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ],
    );

    final helpCard = Container(
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFAFF),
        border: Border.all(color: const Color(0xFFE7DCE5)),
        borderRadius: BorderRadius.circular(isDesktop ? 18 : 22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05752B73),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need help?',
            style: ByHanshiTypography.sans(
              size: isDesktop ? 20 : (isMobile ? 18 : 21),
              weight: FontWeight.w800,
              letterSpacing: -0.5,
              color: c.footerHeading,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "We're here for you",
            style: ByHanshiTypography.sans(
              size: isDesktop ? 16 : (isMobile ? 15 : 18),
              color: c.footerCopy,
            ),
          ),
          const SizedBox(height: 14),
          _FooterHelpContactRow(
            iconSvg: AppAssets.iconPhone,
            label: BrandConstants.phoneDisplay,
            fontSize: isMobile ? 16 : 18,
            onTap: () => _launch(BrandConstants.phoneTel),
          ),
          const SizedBox(height: 8),
          _FooterHelpContactRow(
            iconSvg: AppAssets.iconMail,
            label: BrandConstants.email,
            fontSize: isMobile ? 16 : 18,
            onTap: () => _launch(BrandConstants.emailMailto),
          ),
          const SizedBox(height: 8),
          _FooterHelpContactRow(
            iconSvg: AppAssets.iconWhatsApp,
            label: 'Chat on WhatsApp',
            fontSize: isMobile ? 16 : 18,
            onTap: () => _launch(BrandConstants.whatsappUrl),
          ),
          const SizedBox(height: 16),
          Text(
            BrandConstants.supportHours,
            style: ByHanshiTypography.sans(
              size: isMobile ? 12 : 14,
              height: 1.7,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 16),
          _AnimatedUnderlineTextLink(
            label: 'Bulk order enquiries',
            fontSize: 16,
            onTap: () => context.go('/bulk-orders'),
          ),
        ],
      ),
    );

    final benefitsSection = _FooterAssuranceSection(
      isDesktop: isDesktop,
      isMobile: isMobile,
    );

    final legalBar = isDesktop
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                BrandConstants.copyrightText,
                style: ByHanshiTypography.sans(size: 13, color: c.footerCopy),
              ),
              _PolicyNavLinks(fontSize: 13),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                BrandConstants.copyrightText,
                style: ByHanshiTypography.sans(
                  size: isMobile ? 13 : 16,
                  color: c.footerCopy,
                ),
              ),
              const SizedBox(height: 16),
              _PolicyNavLinks(fontSize: isMobile ? 13 : 16),
            ],
          );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.footerStart, c.footerEnd],
        ),
        border: Border(top: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.only(
        top: isDesktop ? 40 : (isMobile ? 30 : 48),
        bottom: isDesktop ? 24 : 30,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.footerMaxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 115, child: connectBlock),
                      const SizedBox(width: 64),
                      Expanded(flex: 100, child: helpCard),
                    ],
                  )
                else ...[
                  connectBlock,
                  const SizedBox(height: 30),
                  helpCard,
                ],
                SizedBox(height: isDesktop ? 30 : 38),
                benefitsSection,
                SizedBox(height: isDesktop ? 24 : 26),
                legalBar,
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.footerBorder)),
                  ),
                  alignment: Alignment.center,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => _launch(BrandConstants.designerCreditUrl),
                      child: SizedBox(
                        width: isDesktop ? 260 : 250,
                        child: const AdaptiveImage(
                          path: AppAssets.meganaSignature,
                          fit: BoxFit.contain,
                          semanticLabel:
                              'Designed & developed by Kanagala Megana',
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
    );
  }
}

class _FooterHelpContactRow extends StatefulWidget {
  const _FooterHelpContactRow({
    required this.iconSvg,
    required this.label,
    required this.fontSize,
    required this.onTap,
  });

  final String iconSvg;
  final String label;
  final double fontSize;
  final VoidCallback onTap;

  @override
  State<_FooterHelpContactRow> createState() => _FooterHelpContactRowState();
}

class _FooterHelpContactRowState extends State<_FooterHelpContactRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1E0ED),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: SvgPicture.string(
                  widget.iconSvg,
                  width: 21,
                  height: 21,
                  colorFilter: ColorFilter.mode(c.footerAccent, BlendMode.srcIn),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.label,
                  style: ByHanshiTypography.sans(
                    size: widget.fontSize,
                    weight: FontWeight.w700,
                    height: 1.4,
                    color: c.footerAccent,
                  ).copyWith(
                    decoration: _hovered ? TextDecoration.underline : null,
                    decorationColor: c.footerAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterAssuranceSection extends StatelessWidget {
  const _FooterAssuranceSection({
    required this.isDesktop,
    required this.isMobile,
  });

  final bool isDesktop;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final benefits = Row(
      children: [
        Expanded(
          flex: 14,
          child: _BenefitItem(
            svg: AppAssets.iconTruck,
            title: 'Free shipping',
            subtitle: 'on orders from ₹999',
            isDesktop: isDesktop,
            isMobile: isMobile,
            onTap: () => context.go('/pages/shipping'),
          ),
        ),
        SizedBox(width: isMobile ? 10 : 18),
        Expanded(
          flex: 10,
          child: _BenefitItem(
            svg: AppAssets.iconShield,
            title: 'Secure',
            subtitle: 'payments',
            isDesktop: isDesktop,
            isMobile: isMobile,
          ),
        ),
        SizedBox(width: isMobile ? 10 : 18),
        Expanded(
          flex: 9,
          child: _BenefitItem(
            svg: AppAssets.iconReturns,
            title: 'Easy',
            subtitle: 'returns',
            isDesktop: isDesktop,
            isMobile: isMobile,
            onTap: () => context.go('/pages/returns'),
          ),
        ),
      ],
    );

    final paymentBadges = Row(
      mainAxisAlignment:
          isDesktop ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        for (var i = 0; i < AppAssets.paymentBadges.length; i++) ...[
          if (i > 0) SizedBox(width: isMobile ? 5 : 6),
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: isDesktop ? 72 : 96),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE4DFE4)),
                borderRadius: BorderRadius.circular(5),
              ),
              clipBehavior: Clip.antiAlias,
              child: AspectRatio(
                aspectRatio: 76 / 48,
                child: SvgPicture.asset(
                  AppAssets.paymentBadges[i].asset,
                  fit: BoxFit.contain,
                  semanticsLabel: AppAssets.paymentBadges[i].label,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? Colors.transparent : const Color(0x55FFF9FC),
        border: Border(
          top: BorderSide(color: c.footerBorder),
          bottom: BorderSide(color: c.footerBorder),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          if (!isDesktop) ...[
            Positioned(
              left: isMobile ? -18 : -30,
              bottom: -14,
              child: Opacity(
                opacity: 0.5,
                child: SvgPicture.string(
                  AppAssets.svgBotanicalLeaf,
                  width: isMobile ? 85 : 125,
                  height: isMobile ? 110 : 160,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFFCBBCCA),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            Positioned(
              right: isMobile ? -18 : -30,
              bottom: -14,
              child: Transform.scale(
                scaleX: -1,
                child: Opacity(
                  opacity: 0.5,
                  child: SvgPicture.string(
                    AppAssets.svgBotanicalLeaf,
                    width: isMobile ? 85 : 125,
                    height: isMobile ? 110 : 160,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFFCBBCCA),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(flex: 135, child: benefits),
                      const SizedBox(width: 32),
                      Expanded(flex: 100, child: paymentBadges),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      benefits,
                      const SizedBox(height: 24),
                      paymentBadges,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  const _BenefitItem({
    required this.svg,
    required this.title,
    required this.subtitle,
    required this.isDesktop,
    required this.isMobile,
    this.onTap,
  });

  final String svg;
  final String title;
  final String subtitle;
  final bool isDesktop;
  final bool isMobile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = Row(
      children: [
        SvgPicture.string(
          svg,
          width: isDesktop ? 26 : (isMobile ? 23 : 30),
          height: isDesktop ? 26 : (isMobile ? 23 : 30),
          colorFilter: ColorFilter.mode(c.footerAccent, BlendMode.srcIn),
        ),
        SizedBox(width: isMobile ? 8 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ByHanshiTypography.sans(
                  size: isDesktop ? 16 : (isMobile ? 14 : 18),
                  weight: FontWeight.w800,
                  height: 1.3,
                  letterSpacing: -0.35,
                  color: c.footerHeading,
                ),
              ),
              Text(
                subtitle,
                style: ByHanshiTypography.sans(
                  size: isDesktop ? 14 : (isMobile ? 12 : 16),
                  height: 1.4,
                  color: c.footerCopy,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap == null) return content;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: content),
    );
  }
}

class _PolicyNavLinks extends StatelessWidget {
  const _PolicyNavLinks({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const links = [
      (label: 'Terms & Conditions', route: '/pages/terms'),
      (label: 'Privacy Policy', route: '/pages/privacy'),
      (label: 'Refund policy', route: '/pages/returns'),
    ];

    return Wrap(
      spacing: 14,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < links.length; i++) ...[
          if (i > 0)
            Container(width: 1, height: 14, color: const Color(0xFFCBBCCA)),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => context.go(links[i].route),
              child: Text(
                links[i].label,
                style: ByHanshiTypography.sans(
                  size: fontSize,
                  color: c.footerCopy,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Reusable animated underline link matching `.text-link` across pages.
class _AnimatedUnderlineTextLink extends StatefulWidget {
  const _AnimatedUnderlineTextLink({
    required this.label,
    required this.onTap,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  State<_AnimatedUnderlineTextLink> createState() =>
      _AnimatedUnderlineTextLinkState();
}

class _AnimatedUnderlineTextLinkState
    extends State<_AnimatedUnderlineTextLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.ink)),
          ),
          child: Text(
            widget.label,
            style: ByHanshiTypography.sans(
              size: widget.fontSize,
              color: _hovered ? c.olive : c.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Public reusable version of `.text-link` for homepage & subpages.
class EditorialTextLink extends StatelessWidget {
  const EditorialTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return _AnimatedUnderlineTextLink(
      label: label,
      onTap: onTap,
      fontSize: fontSize,
    );
  }
}
