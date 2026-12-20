import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/storefront_shell.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({
    super.key,
    this.initialCategory,
    this.initialQuery,
    this.initialSort,
  });

  final String? initialCategory;
  final String? initialQuery;
  final String? initialSort;

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  static const int _pageSize = 12;

  late String? _category = _normalizeCategory(widget.initialCategory);
  late String _query = widget.initialQuery ?? '';
  late String _sort = widget.initialSort ?? 'featured';
  bool _inStockOnly = false;
  int? _minPrice;
  int? _maxPrice;
  int _currentPage = 1;

  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();

  String? _normalizeCategory(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw == 'curated-combos') return 'curated-cobos';
    return raw;
  }

  @override
  void didUpdateWidget(covariant ShopPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextCat = _normalizeCategory(widget.initialCategory);
    final nextQuery = widget.initialQuery ?? '';
    final nextSort = widget.initialSort ?? 'featured';
    if (nextCat != _normalizeCategory(oldWidget.initialCategory) ||
        nextQuery != (oldWidget.initialQuery ?? '') ||
        nextSort != (oldWidget.initialSort ?? 'featured')) {
      setState(() {
        _category = nextCat;
        _query = nextQuery;
        _sort = nextSort;
        _currentPage = 1;
      });
    }
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  List<ProductModel> _filterAndSort(List<ProductModel> all) {
    final q = _query.trim().toLowerCase();
    var list = all.where((p) {
      if (p.isUpcoming) return false;
      if (_category != null && p.categorySlug != _category) return false;
      if (_inStockOnly && !p.inStock) return false;
      if (_minPrice != null && p.priceInr < _minPrice!) return false;
      if (_maxPrice != null && p.priceInr > _maxPrice!) return false;
      if (q.isNotEmpty) {
        final match = p.title.toLowerCase().contains(q) ||
            p.categoryName.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case 'newest':
        list.sort((a, b) =>
            (b.isNewCollection ? 1 : 0).compareTo(a.isNewCollection ? 1 : 0));
      case 'price_asc':
        list.sort((a, b) => a.priceInr.compareTo(b.priceInr));
      case 'price_desc':
        list.sort((a, b) => b.priceInr.compareTo(a.priceInr));
      default:
        break;
    }
    return list;
  }

  void _applyPriceRange() {
    setState(() {
      _minPrice = int.tryParse(_minCtrl.text.trim());
      _maxPrice = int.tryParse(_maxCtrl.text.trim());
      _currentPage = 1;
    });
  }

  void _clearAllFilters() {
    _minCtrl.clear();
    _maxCtrl.clear();
    setState(() {
      _category = null;
      _query = '';
      _sort = 'featured';
      _inStockOnly = false;
      _minPrice = null;
      _maxPrice = null;
      _currentPage = 1;
    });
    context.go('/shop');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isCompactSidebar = context.screenWidth <= Breakpoints.tablet;
    final collections = ref.watch(collectionsProvider).valueOrNull ?? const [];
    final productsAsync = ref.watch(productsProvider);

    final activeCollection = _category == null
        ? null
        : collections.where((col) => col.slug == _category).firstOrNull;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 20 : 32,
            bottom: isMobile ? 40 : 64,
          ),
          child: productsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Text('Unable to load products: $err'),
            ),
            data: (allProducts) {
              final filtered = _filterAndSort(allProducts);
              final totalPages =
                  (filtered.length / _pageSize).ceil().clamp(1, 999);
              final safePage = _currentPage.clamp(1, totalPages);
              final start = (safePage - 1) * _pageSize;
              final pageItems =
                  filtered.skip(start).take(_pageSize).toList();

              final sidebar = _ShopFiltersSidebar(
                collections: collections,
                selectedSlug: _category,
                isHorizontal: isCompactSidebar,
                minCtrl: _minCtrl,
                maxCtrl: _maxCtrl,
                onSelectCategory: (slug) {
                  setState(() {
                    _category = slug;
                    _currentPage = 1;
                  });
                  if (slug == null) {
                    context.go('/shop');
                  } else {
                    context.go('/shop?category=$slug');
                  }
                },
                onApplyPrice: _applyPriceRange,
              );

              final productsArea = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Intro / Breadcrumbs / Active query
                  if (activeCollection != null || _query.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _query.isNotEmpty
                                ? 'SEARCH RESULTS'
                                : 'COLLECTION',
                            style: ByHanshiTypography.eyebrow(
                              color: c.gold,
                              size: 11,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _query.isNotEmpty
                                ? 'Results for "$_query"'
                                : activeCollection!.name,
                            style: ByHanshiTypography.serif(
                              size: isMobile ? 32 : 44,
                              color: c.ink,
                            ),
                          ),
                          if (activeCollection != null &&
                              activeCollection.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              activeCollection.description,
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 15 : 17,
                                color: c.muted,
                              ),
                            ),
                          ],
                          if (_query.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            EditorialTextLink(
                              label: 'Clear search',
                              fontSize: 14,
                              onTap: _clearAllFilters,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Toolbar: count + In stock chip + Sort dropdown
                  Container(
                    padding: const EdgeInsets.only(bottom: 15),
                    margin: EdgeInsets.only(bottom: isMobile ? 16 : 22),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: isMobile ? 10 : 16,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${filtered.length} ${filtered.length == 1 ? 'product' : 'products'}',
                                style: ByHanshiTypography.sans(
                                  size: isMobile ? 12 : 14,
                                  color: c.muted,
                                ),
                              ),
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _inStockOnly = !_inStockOnly;
                                    _currentPage = 1;
                                  }),
                                  child: Container(
                                    constraints: BoxConstraints(
                                      minHeight: isMobile ? 38 : 40,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isMobile ? 10 : 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _inStockOnly
                                          ? c.olive
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: _inStockOnly ? c.olive : c.line,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'In stock only',
                                      style: ByHanshiTypography.sans(
                                        size: isMobile ? 12 : 14,
                                        color: _inStockOnly
                                            ? Colors.white
                                            : c.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: c.paper,
                            border: Border.all(color: c.line),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _sort,
                              dropdownColor: c.paper,
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 12 : 14,
                                color: c.ink,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'featured',
                                  child: Text('Featured'),
                                ),
                                DropdownMenuItem(
                                  value: 'newest',
                                  child: Text('Newest'),
                                ),
                                DropdownMenuItem(
                                  value: 'price_asc',
                                  child: Text('Price: Low to High'),
                                ),
                                DropdownMenuItem(
                                  value: 'price_desc',
                                  child: Text('Price: High to Low'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _sort = v);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Grid or Empty State
                  if (pageItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 70,
                      ),
                      decoration: BoxDecoration(border: Border.all(color: c.line)),
                      child: Column(
                        children: [
                          Text(
                            'No matching pieces found',
                            textAlign: TextAlign.center,
                            style: ByHanshiTypography.serif(
                              size: 34,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Try clearing a filter or explore all of our ceramic collections.',
                            textAlign: TextAlign.center,
                            style: ByHanshiTypography.sans(
                              size: 16,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _clearAllFilters,
                            child: const Text('View all products'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = isMobile || isCompactSidebar ? 2 : 3;
                        final colGap = isMobile ? 16.0 : 24.0;
                        final rowGap = isMobile ? 34.0 : 40.0;
                        final itemWidth =
                            (constraints.maxWidth - colGap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: colGap,
                          runSpacing: rowGap,
                          children: [
                            for (var i = 0; i < pageItems.length; i++)
                              SizedBox(
                                width: itemWidth,
                                child: ProductCard(
                                  product: pageItems[i],
                                  revealDelay:
                                      Duration(milliseconds: (i % 3) * 60),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    if (totalPages > 1) ...[
                      const SizedBox(height: 36),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var p = 1; p <= totalPages; p++)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: GestureDetector(
                                onTap: () => setState(() => _currentPage = p),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p == safePage
                                        ? c.ink
                                        : Colors.transparent,
                                    border: Border.all(color: c.line),
                                  ),
                                  child: Text(
                                    '$p',
                                    style: ByHanshiTypography.sans(
                                      size: 13,
                                      color:
                                          p == safePage ? Colors.white : c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ],
              );

              if (isCompactSidebar) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    sidebar,
                    const SizedBox(height: 22),
                    productsArea,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 195, child: sidebar),
                  const SizedBox(width: 40),
                  Expanded(child: productsArea),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShopFiltersSidebar extends StatelessWidget {
  const _ShopFiltersSidebar({
    required this.collections,
    required this.selectedSlug,
    required this.isHorizontal,
    required this.minCtrl,
    required this.maxCtrl,
    required this.onSelectCategory,
    required this.onApplyPrice,
  });

  final List<CollectionModel> collections;
  final String? selectedSlug;
  final bool isHorizontal;
  final TextEditingController minCtrl;
  final TextEditingController maxCtrl;
  final ValueChanged<String?> onSelectCategory;
  final VoidCallback onApplyPrice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final categoryItems = [
      (slug: null as String?, label: 'All products'),
      for (final col in collections) (slug: col.slug as String?, label: col.name),
    ];

    final categoryWidgets = [
      for (final item in categoryItems)
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onSelectCategory(item.slug),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                item.label,
                style: ByHanshiTypography.sans(
                  size: 15,
                  weight: selectedSlug == item.slug
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: selectedSlug == item.slug ? c.ink : c.muted,
                ),
              ),
            ),
          ),
        ),
    ];

    final priceFilter = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price (₹)',
          style: ByHanshiTypography.sans(
            size: 15,
            weight: FontWeight.w600,
            color: c.ink,
          ),
        ),
        const SizedBox(height: 10),
        if (isHorizontal)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 90,
                child: TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Min ₹'),
                ),
              ),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Max ₹'),
                ),
              ),
              ElevatedButton(
                onPressed: onApplyPrice,
                child: const Text('Apply'),
              ),
            ],
          )
        else ...[
          TextField(
            controller: minCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Min ₹'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: maxCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Max ₹'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onApplyPrice,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
              child: const Text('Apply'),
            ),
          ),
        ],
      ],
    );

    return Container(
      padding: isHorizontal ? const EdgeInsets.only(bottom: 20) : EdgeInsets.zero,
      decoration: isHorizontal
          ? BoxDecoration(border: Border(bottom: BorderSide(color: c.line)))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Collections',
            style: ByHanshiTypography.sans(
              size: 17,
              weight: FontWeight.w600,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 14),
          if (isHorizontal)
            Wrap(spacing: 14, runSpacing: 10, children: categoryWidgets)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final w in categoryWidgets) ...[
                  w,
                  const SizedBox(height: 6),
                ],
              ],
            ),
          const SizedBox(height: 24),
          priceFilter,
        ],
      ),
    );
  }
}
