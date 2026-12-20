import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/constants/brand_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/adaptive_image.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';

/// Exact replica of `.account-dashboard` + `.account-order-card` + `.account-address-grid`
/// + `.customer-address-editor` from editorial.css.
class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _profileSeeded = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _openAddressEditor([AddressModel? existing]) async {
    final result = await showDialog<AddressModel>(
      context: context,
      builder: (_) => _AddressEditorDialog(initial: existing),
    );
    if (result != null) {
      await ref.read(addressesProvider.notifier).saveAddress(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isStacked = context.screenWidth <= Breakpoints.accountMobile;

    final userAsync = ref.watch(authProvider);
    final ordersAsync = ref.watch(ordersProvider);
    final addressesAsync = ref.watch(addressesProvider);
    final favsCount = ref.watch(favouritesProvider).length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1400),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isStacked ? 28 : 44,
            bottom: isStacked ? 44 : 64,
          ),
          child: userAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (user) {
              if (user == null) {
                return Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: c.cardGlass,
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Sign in to view your account',
                        textAlign: TextAlign.center,
                        style: ByHanshiTypography.serif(size: 32, color: c.ink),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Access your ByHanshi orders, saved addresses, and profile using your mobile number.',
                        textAlign: TextAlign.center,
                        style: ByHanshiTypography.sans(
                          size: 16,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('Sign in / Register'),
                      ),
                    ],
                  ),
                );
              }

              if (!_profileSeeded) {
                _profileSeeded = true;
                _nameCtrl.text = user.name;
                _emailCtrl.text = user.email;
              }

              final orders = ordersAsync.valueOrNull ?? const [];
              final addresses = addressesAsync.valueOrNull ?? const [];

              final mainColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Orders Panel
                  _AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Your Orders',
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 19 : 21,
                                weight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: c.ink,
                              ),
                            ),
                            Text(
                              '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',
                              style: ByHanshiTypography.sans(
                                size: 13,
                                color: c.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        if (orders.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              children: [
                                Text(
                                  'No orders yet',
                                  style: ByHanshiTypography.serif(
                                    size: isMobile ? 25 : 28,
                                    color: c.ink,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Once you place an order, you can track delivery updates and view receipts right here.',
                                  textAlign: TextAlign.center,
                                  style: ByHanshiTypography.sans(
                                    size: 15,
                                    color: c.muted,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () => context.go('/shop'),
                                  child: const Text('Explore collection'),
                                ),
                              ],
                            ),
                          )
                        else
                          for (var i = 0; i < orders.length; i++) ...[
                            if (i > 0) const SizedBox(height: 16),
                            _AccountOrderCard(order: orders[i]),
                          ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Saved Addresses Panel
                  _AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            Text(
                              'Saved Addresses',
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 19 : 21,
                                weight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: c.ink,
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () => _openAddressEditor(),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: c.line),
                                foregroundColor: c.ink,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('+ Add address'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (addresses.isEmpty)
                          Text(
                            'No addresses saved yet. Add one for faster checkout.',
                            style: ByHanshiTypography.sans(
                              size: 14,
                              color: c.muted,
                            ),
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final singleCol =
                                  context.screenWidth <= Breakpoints.accountTablet;
                              final gap = 16.0;
                              final cardW = singleCol
                                  ? constraints.maxWidth
                                  : (constraints.maxWidth - gap) / 2;
                              return Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  for (final addr in addresses)
                                    SizedBox(
                                      width: cardW,
                                      child: _AddressCard(
                                        address: addr,
                                        onEdit: () => _openAddressEditor(addr),
                                        onDelete: () => ref
                                            .read(addressesProvider.notifier)
                                            .deleteAddress(addr.id),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              );

              final sidebarColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5E9F0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Signed in mobile number',
                                style: ByHanshiTypography.sans(
                                  size: 12,
                                  color: c.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '+91 ${user.phone}',
                                style: ByHanshiTypography.sans(
                                  size: 17,
                                  weight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Profile Details',
                          style: ByHanshiTypography.sans(
                            size: 18,
                            weight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Name',
                          style: ByHanshiTypography.sans(size: 14, color: c.ink),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            fillColor: Color(0xFFFFFDFD),
                            filled: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Email (optional)',
                          style: ByHanshiTypography.sans(size: 14, color: c.ink),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            fillColor: Color(0xFFFFFDFD),
                            filled: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(authProvider.notifier).updateProfile(
                                  user.copyWith(
                                    name: _nameCtrl.text.trim(),
                                    email: _emailCtrl.text.trim(),
                                  ),
                                );
                          },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: const Text('Save changes'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need help with an order?',
                          style: ByHanshiTypography.sans(
                            size: 17,
                            weight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Our support team replies Monday–Saturday, 10 AM–7 PM IST.',
                          style: ByHanshiTypography.sans(
                            size: 14,
                            height: 1.6,
                            color: c.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => launchUrl(
                            Uri.parse(BrandConstants.whatsappUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(
                            'Chat on WhatsApp →',
                            style: ByHanshiTypography.sans(
                              size: 14,
                              weight: FontWeight.w700,
                              color: c.olive,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Welcome header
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
                            'YOUR ACCOUNT',
                            style: ByHanshiTypography.eyebrow(
                              color: c.olive,
                              size: 11,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Welcome back${user.name.isNotEmpty ? ', ${user.name}' : ''}',
                            style: ByHanshiTypography.serif(
                              size: isMobile ? 32 : 42,
                              color: c.ink,
                            ),
                          ),
                        ],
                      ),
                      if (isMobile) const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () async {
                          await ref.read(authProvider.notifier).signOut();
                          if (context.mounted) context.go('/');
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: c.line),
                          foregroundColor: c.ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),

                  // Shortcut pills bar
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 26),
                    padding: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Wrap(
                      spacing: 24,
                      runSpacing: 10,
                      children: [
                        _ShortcutCount('Orders', orders.length),
                        _ShortcutCount('Addresses', addresses.length),
                        GestureDetector(
                          onTap: () => context.go('/favourites'),
                          child: _ShortcutCount('Favourites', favsCount),
                        ),
                      ],
                    ),
                  ),

                  if (isStacked)
                    Column(
                      children: [
                        mainColumn,
                        const SizedBox(height: 24),
                        sidebarColumn,
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 17, child: mainColumn),
                        const SizedBox(width: 26),
                        Expanded(flex: 10, child: sidebarColumn),
                      ],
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

class _AccountPanel extends StatelessWidget {
  const _AccountPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 26),
      decoration: BoxDecoration(
        color: c.cardGlass,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
      ),
      child: child,
    );
  }
}

class _ShortcutCount extends StatelessWidget {
  const _ShortcutCount(this.label, this.count);

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: ByHanshiTypography.sans(
            size: 14,
            weight: FontWeight.w600,
            color: c.muted,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEEDCE6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: ByHanshiTypography.sans(
              size: 11,
              weight: FontWeight.w600,
              color: c.olive,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountOrderCard extends StatelessWidget {
  const _AccountOrderCard({required this.order});

  final OrderModel order;

  (Color bg, Color fg) _pillColors(ByHanshiColors c) => switch (order.status) {
        OrderStatus.pending => (c.statusPendingBg, c.statusPendingFg),
        OrderStatus.confirmed => (c.statusTransitBg, c.statusTransitFg),
        OrderStatus.transit => (c.statusTransitBg, c.statusTransitFg),
        OrderStatus.complete => (c.statusCompleteBg, c.statusCompleteFg),
        OrderStatus.cancelled => (c.statusCancelledBg, c.statusCancelledFg),
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isMobile = context.isMobile;
    final (bg, fg) = _pillColors(c);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDFD),
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 20,
              vertical: isMobile ? 14 : 18,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: ByHanshiTypography.sans(
                          size: isMobile ? 13 : 14,
                          weight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.orderDate(order.createdAt),
                        style: ByHanshiTypography.sans(
                          size: 12,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.label,
                    style: ByHanshiTypography.sans(
                      size: isMobile ? 10 : 11,
                      weight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isMobile ? 14 : 20),
            child: Row(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < order.items.take(3).length; i++) ...[
                      if (i > 0) const SizedBox(width: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: AdaptiveImage(
                          path: order.items[i].imagePath,
                          width: isMobile ? 48 : 58,
                          height: isMobile ? 58 : 68,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.items.map((i) => i.title).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ByHanshiTypography.sans(
                          size: 14,
                          weight: FontWeight.w600,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.items.fold<int>(0, (s, i) => s + i.quantity)} items',
                        style: ByHanshiTypography.sans(
                          size: 12,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFFF9F0F5),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 20,
              vertical: 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.inr(order.totalInr),
                      style: ByHanshiTypography.sans(
                        size: 17,
                        weight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                    Text(
                      order.paymentPaid ? 'Paid' : 'Payment pending',
                      style: ByHanshiTypography.sans(size: 12, color: c.muted),
                    ),
                  ],
                ),
                OutlinedButton(
                  onPressed: () => context.go('/orders/${order.id}'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFFAFC),
                    side: BorderSide(color: c.line),
                    foregroundColor: c.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('View order'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  final AddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                address.label,
                style: ByHanshiTypography.sans(
                  size: 15,
                  weight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.cream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Default',
                    style: ByHanshiTypography.sans(
                      size: 11,
                      weight: FontWeight.w600,
                      color: c.olive,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${address.fullName}\n${address.line1}${address.line2.isNotEmpty ? ', ${address.line2}' : ''}\n${address.city}, ${address.state} – ${address.pincode}',
            style: ByHanshiTypography.sans(
              size: 14,
              height: 1.7,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Phone: ${address.phone}',
            style: ByHanshiTypography.sans(size: 13, color: c.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Text(
                  'Edit',
                  style: ByHanshiTypography.sans(size: 13, color: c.muted)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Text(
                  'Delete',
                  style: ByHanshiTypography.sans(size: 13, color: c.muted)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddressEditorDialog extends StatefulWidget {
  const _AddressEditorDialog({this.initial});

  final AddressModel? initial;

  @override
  State<_AddressEditorDialog> createState() => _AddressEditorDialogState();
}

class _AddressEditorDialogState extends State<_AddressEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _labelCtrl =
      TextEditingController(text: widget.initial?.label ?? 'Home');
  late final _nameCtrl =
      TextEditingController(text: widget.initial?.fullName ?? '');
  late final _phoneCtrl =
      TextEditingController(text: widget.initial?.phone ?? '');
  late final _line1Ctrl =
      TextEditingController(text: widget.initial?.line1 ?? '');
  late final _line2Ctrl =
      TextEditingController(text: widget.initial?.line2 ?? '');
  late final _cityCtrl =
      TextEditingController(text: widget.initial?.city ?? '');
  late final _stateCtrl =
      TextEditingController(text: widget.initial?.state ?? '');
  late final _pinCtrl =
      TextEditingController(text: widget.initial?.pincode ?? '');
  late bool _isDefault = widget.initial?.isDefault ?? true;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Dialog(
      backgroundColor: c.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.initial == null ? 'Add new address' : 'Edit address',
                  style: ByHanshiTypography.serif(size: 28, color: c.ink),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _labelCtrl,
                  decoration: const InputDecoration(labelText: 'Address label'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  validator: (v) =>
                      (v == null || v.trim().length < 10) ? 'Invalid phone' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _line1Ctrl,
                  decoration: const InputDecoration(labelText: 'Address line 1'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _line2Ctrl,
                  decoration: const InputDecoration(
                      labelText: 'Address line 2 (optional)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(labelText: 'City'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stateCtrl,
                        decoration: const InputDecoration(labelText: 'State'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pinCtrl,
                  decoration: const InputDecoration(labelText: 'PIN code'),
                  validator: (v) =>
                      (v == null || v.trim().length != 6) ? '6 digits' : null,
                ),
                CheckboxListTile(
                  value: _isDefault,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setState(() => _isDefault = v ?? false),
                  title: const Text('Set as default address'),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        Navigator.of(context).pop(
                          AddressModel(
                            id: widget.initial?.id ?? '',
                            label: _labelCtrl.text.trim(),
                            fullName: _nameCtrl.text.trim(),
                            phone: _phoneCtrl.text.trim(),
                            line1: _line1Ctrl.text.trim(),
                            line2: _line2Ctrl.text.trim(),
                            city: _cityCtrl.text.trim(),
                            state: _stateCtrl.text.trim(),
                            pincode: _pinCtrl.text.trim(),
                            isDefault: _isDefault,
                          ),
                        );
                      },
                      child: const Text('Save address'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
