import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/constants/brand_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/adaptive_image.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';

/// Exact replica of `.bulk-enquiry` + `.bulk-product-picker` from editorial.css.
class BulkOrdersPage extends ConsumerStatefulWidget {
  const BulkOrdersPage({super.key});

  @override
  ConsumerState<BulkOrdersPage> createState() => _BulkOrdersPageState();
}

class _BulkOrdersPageState extends ConsumerState<BulkOrdersPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  final Map<String, int> _selectedQuantities = {};
  final Map<String, TextEditingController> _qtyControllers = {};
  String _searchQuery = '';
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _companyCtrl.dispose();
    _notesCtrl.dispose();
    _searchCtrl.dispose();
    for (final ctrl in _qtyControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  TextEditingController _qtyControllerFor(String slug) {
    return _qtyControllers.putIfAbsent(
      slug,
      () => TextEditingController(
        text: (_selectedQuantities[slug] ?? 10).toString(),
      ),
    );
  }

  void _toggleProduct(String slug, bool selected) {
    setState(() {
      if (selected) {
        final existing = int.tryParse(_qtyControllerFor(slug).text) ?? 10;
        _selectedQuantities[slug] = existing.clamp(1, 5000);
      } else {
        _selectedQuantities.remove(slug);
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final enquiry = BulkEnquiry(
        id: 'bulk-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        company: _companyCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        items: Map<String, int>.from(_selectedQuantities),
        createdAt: DateTime.now(),
      );
      await ref.read(storeRepositoryProvider).submitBulkEnquiry(enquiry);
      setState(() => _submitted = true);
      ref
          .read(toastProvider.notifier)
          .show('Bulk enquiry submitted! We will reply within 24 hours.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isStacked = context.screenWidth <= Breakpoints.bulkMobile;
    final products = (ref.watch(productsProvider).valueOrNull ?? const [])
        .where((p) => !p.isUpcoming)
        .toList();

    final filtered = products.where((p) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.title.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q);
    }).toList();

    final totalUnits =
        _selectedQuantities.values.fold<int>(0, (sum, q) => sum + q);

    final copyCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GIFTING & WHOLESALE',
          style: ByHanshiTypography.eyebrow(color: c.gold, size: 12),
        ),
        const SizedBox(height: 16),
        Text(
          'Bulk Order Enquiries',
          style: ByHanshiTypography.serif(
            size: isStacked ? 38 : context.clampFluid(38, 0.05, 64),
            height: 1.1,
            color: c.ink,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Planning wedding favours, housewarming hampers, café tableware, or corporate Diwali/festive gifting? Select the pieces you have in mind and share your approximate quantities for custom wholesale pricing and packaging.',
          style: ByHanshiTypography.sans(
            size: isMobile ? 16 : 17,
            height: 1.8,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Direct Bulk Desk:\n• Phone: ${BrandConstants.phoneDisplay}\n• Email: ${BrandConstants.email}\n• Hours: ${BrandConstants.supportHours}',
          style: ByHanshiTypography.sans(
            size: 15,
            height: 1.8,
            color: c.ink,
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => launchUrl(
            Uri.parse(BrandConstants.whatsappUrl),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.chat_bubble_outline, size: 18),
          label: const Text('Discuss on WhatsApp'),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: c.olive),
            foregroundColor: c.olive,
          ),
        ),
      ],
    );

    final formCard = Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: BoxDecoration(
        color: const Color(0x73FFFFFF),
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(24),
      ),
      child: _submitted
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enquiry received!',
                  style: ByHanshiTypography.serif(size: 30, color: c.ink),
                ),
                const SizedBox(height: 12),
                Text(
                  'Thank you, ${_nameCtrl.text.trim()}. Our team has logged your request (${_selectedQuantities.length} item(s), $totalUnits total units) and will respond on WhatsApp/email shortly.',
                  style: ByHanshiTypography.sans(
                    size: 16,
                    height: 1.7,
                    color: c.muted,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _submitted = false),
                  child: const Text('Send another enquiry'),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (context.screenWidth <= Breakpoints.narrow) ...[
                    _BulkField(
                      label: 'Your name',
                      ctrl: _nameCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    _BulkField(
                      label: 'Phone / WhatsApp',
                      ctrl: _phoneCtrl,
                      keyboard: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Enter valid phone'
                          : null,
                    ),
                    _BulkField(
                      label: 'Email address',
                      ctrl: _emailCtrl,
                      keyboard: TextInputType.emailAddress,
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Enter valid email'
                          : null,
                    ),
                    _BulkField(
                      label: 'Company / Occasion (optional)',
                      ctrl: _companyCtrl,
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _BulkField(
                            label: 'Your name',
                            ctrl: _nameCtrl,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _BulkField(
                            label: 'Phone / WhatsApp',
                            ctrl: _phoneCtrl,
                            keyboard: TextInputType.phone,
                            validator: (v) =>
                                (v == null || v.trim().length < 10)
                                    ? 'Enter valid phone'
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _BulkField(
                            label: 'Email address',
                            ctrl: _emailCtrl,
                            keyboard: TextInputType.emailAddress,
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Enter valid email'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _BulkField(
                            label: 'Company / Occasion',
                            ctrl: _companyCtrl,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),
                  Text(
                    'Select pieces & quantities',
                    style: ByHanshiTypography.sans(
                      size: 19,
                      weight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tick any pieces you are interested in and enter your estimated quantity.',
                    style: ByHanshiTypography.sans(size: 13, color: c.muted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Filter products by name or collection…',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: context.screenWidth <= Breakpoints.narrow
                          ? 380
                          : 400,
                    ),
                    child: filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'No matching pieces found.',
                              style: ByHanshiTypography.sans(
                                size: 13,
                                color: c.muted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 9),
                            itemBuilder: (context, idx) {
                              final item = filtered[idx];
                              final selected =
                                  _selectedQuantities.containsKey(item.slug);
                              final qtyCtrl = _qtyControllerFor(item.slug);
                              final narrow =
                                  context.screenWidth <= Breakpoints.narrow;

                              return Container(
                                padding: EdgeInsets.all(narrow ? 8 : 10),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFFAEDF3)
                                      : const Color(0x8CFFFFFF),
                                  border: Border.all(
                                    color: selected ? c.olive : c.line,
                                  ),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            _toggleProduct(item.slug, !selected),
                                        behavior: HitTestBehavior.opaque,
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              value: selected,
                                              activeColor: c.olive,
                                              onChanged: (v) => _toggleProduct(
                                                item.slug,
                                                v ?? false,
                                              ),
                                            ),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: AdaptiveImage(
                                                path: item.primaryImage,
                                                width: narrow ? 42 : 52,
                                                height: narrow ? 42 : 52,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.title,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        ByHanshiTypography.sans(
                                                      size: narrow ? 12 : 13,
                                                      weight: FontWeight.w600,
                                                      height: 1.4,
                                                      color: c.ink,
                                                    ),
                                                  ),
                                                  if (!narrow)
                                                    Text(
                                                      '${item.categoryName} · ${Formatters.inr(item.priceInr)}',
                                                      style: ByHanshiTypography
                                                          .sans(
                                                        size: 11,
                                                        color: c.muted,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: narrow ? 62 : 75,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Qty',
                                            style: ByHanshiTypography.sans(
                                              size: 10,
                                              color: c.muted,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          TextField(
                                            controller: qtyCtrl,
                                            enabled: selected,
                                            keyboardType: TextInputType.number,
                                            onChanged: (v) {
                                              if (!selected) return;
                                              final parsed =
                                                  int.tryParse(v.trim()) ?? 1;
                                              setState(() {
                                                _selectedQuantities[item.slug] =
                                                    parsed.clamp(1, 5000);
                                              });
                                            },
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 8,
                                              ),
                                              fillColor: Color(0xFFFFFAFC),
                                              filled: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 14),
                  Text(
                    _selectedQuantities.isEmpty
                        ? 'No items selected yet (optional — you can also describe below).'
                        : '${_selectedQuantities.length} item(s) selected · $totalUnits total units',
                    style: ByHanshiTypography.sans(
                      size: 13,
                      weight: FontWeight.w600,
                      color: c.olive,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Additional notes / delivery city & date',
                    style: ByHanshiTypography.sans(size: 14, color: c.ink),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Event date, gift-box preferences, city…',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: Text(
                        _submitting
                            ? 'Sending enquiry…'
                            : 'Submit bulk enquiry',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isStacked ? 32 : 60,
            bottom: isStacked ? 48 : 80,
          ),
          child: isStacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    copyCol,
                    const SizedBox(height: 30),
                    formCard,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: copyCol),
                    SizedBox(width: context.clampFluid(30, 0.06, 100)),
                    Expanded(child: formCard),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BulkField extends StatelessWidget {
  const _BulkField({
    required this.label,
    required this.ctrl,
    this.keyboard,
    this.validator,
  });

  final String label;
  final TextEditingController ctrl;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: ByHanshiTypography.sans(
              size: 14,
              color: context.colors.ink,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: keyboard,
            validator: validator,
          ),
        ],
      ),
    );
  }
}
