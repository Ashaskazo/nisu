import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/store_models.dart';
import '../../state/store_providers.dart';

/// Matches `.checkout-layout`, `.checkout-form`, `.payment-choice`, and
/// `.payment-launch` from store.css & editorial.css.
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _line2Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _paymentMethod = 'UPI (PhonePe / GPay / Paytm)';
  bool _acceptedTerms = true;
  bool _submitting = false;
  bool _prefilled = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _prefillAddress(AddressModel addr) {
    _nameCtrl.text = addr.fullName;
    _phoneCtrl.text = addr.phone;
    _line1Ctrl.text = addr.line1;
    _line2Ctrl.text = addr.line2;
    _cityCtrl.text = addr.city;
    _stateCtrl.text = addr.state;
    _pincodeCtrl.text = addr.pincode;
  }

  Future<void> _submitOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_acceptedTerms) {
      ref
          .read(toastProvider.notifier)
          .show('Please accept the Terms & Refund policy to continue.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final addr = AddressModel(
        id: 'ship-${DateTime.now().millisecondsSinceEpoch}',
        label: 'Shipping',
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        line1: _line1Ctrl.text.trim(),
        line2: _line2Ctrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
      );

      final isCod = _paymentMethod.startsWith('Cash on Delivery');
      final order = await ref.read(ordersProvider.notifier).placeOrder(
            shippingAddress: addr,
            paymentMethod: _paymentMethod,
            markPaidImmediately: isCod,
            note: _noteCtrl.text.trim(),
          );

      if (!mounted) return;
      if (isCod) {
        context.go('/orders/${order.id}');
      } else {
        context.go('/payment-launch/${order.id}');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isStacked = context.screenWidth <= Breakpoints.tablet;
    final cart = ref.watch(cartProvider);
    final user = ref.watch(authProvider).valueOrNull;
    final addresses = ref.watch(addressesProvider).valueOrNull ?? const [];

    if (!_prefilled && user != null && addresses.isNotEmpty) {
      _prefilled = true;
      final def = addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.first;
      _prefillAddress(def);
    }

    if (cart.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
          child: Column(
            children: [
              Text(
                'Your bag is empty',
                style: ByHanshiTypography.serif(size: 36, color: c.ink),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/shop'),
                child: const Text('Return to Shop'),
              ),
            ],
          ),
        ),
      );
    }

    final formColumn = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shipping details',
            style: ByHanshiTypography.serif(size: 26, color: c.ink),
          ),
          if (user == null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Checking out as guest.',
                  style: ByHanshiTypography.sans(size: 15, color: c.muted),
                ),
                GestureDetector(
                  onTap: () => context.go('/login'),
                  child: Text(
                    'Sign in with phone OTP',
                    style: ByHanshiTypography.sans(
                      size: 15,
                      weight: FontWeight.w600,
                      color: c.olive,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ] else if (addresses.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final addr in addresses)
                  ActionChip(
                    label: Text('${addr.label}: ${addr.city} (${addr.pincode})'),
                    backgroundColor: c.cream,
                    side: BorderSide(color: c.line),
                    onPressed: () => setState(() => _prefillAddress(addr)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 22),

          _CheckoutGrid(
            isMobile: isMobile,
            left: _LabeledField(
              label: 'Full name',
              child: TextFormField(
                controller: _nameCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            right: _LabeledField(
              label: 'Phone number (for courier & WhatsApp updates)',
              child: TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.trim().length < 10)
                        ? 'Enter 10-digit phone'
                        : null,
              ),
            ),
          ),
          _LabeledField(
            label: 'Address line 1 (House / Flat / Street)',
            child: TextFormField(
              controller: _line1Ctrl,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
          ),
          _LabeledField(
            label: 'Apartment, landmark, or area (optional)',
            child: TextFormField(controller: _line2Ctrl),
          ),
          _CheckoutGrid(
            isMobile: isMobile,
            left: _LabeledField(
              label: 'City',
              child: TextFormField(
                controller: _cityCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            right: _LabeledField(
              label: 'State',
              child: TextFormField(
                controller: _stateCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
          ),
          _CheckoutGrid(
            isMobile: isMobile,
            left: _LabeledField(
              label: 'PIN code',
              child: TextFormField(
                controller: _pincodeCtrl,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || v.trim().length != 6)
                        ? 'Enter 6-digit PIN'
                        : null,
              ),
            ),
            right: _LabeledField(
              label: 'Gift / delivery note (optional)',
              child: TextFormField(controller: _noteCtrl),
            ),
          ),

          const SizedBox(height: 18),
          Text(
            'Payment method',
            style: ByHanshiTypography.serif(size: 26, color: c.ink),
          ),
          const SizedBox(height: 16),
          for (final method in const [
            (
              title: 'UPI (PhonePe / GPay / Paytm)',
              desc: 'Instant UPI QR or app payment across all Indian UPI apps.',
            ),
            (
              title: 'Cards & Netbanking (Visa / Mastercard / RuPay)',
              desc: 'Pay securely via encrypted Indian card or bank gateway.',
            ),
            (
              title: 'Cash on Delivery',
              desc: 'Pay in cash or UPI upon delivery at your doorstep.',
            ),
          ])
            GestureDetector(
              onTap: () => setState(() => _paymentMethod = method.title),
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _paymentMethod == method.title
                      ? c.cream
                      : Colors.transparent,
                  border: Border.all(
                    color: _paymentMethod == method.title ? c.olive : c.line,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _paymentMethod == method.title
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _paymentMethod == method.title ? c.olive : c.muted,
                      size: 20,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method.title,
                            style: ByHanshiTypography.sans(
                              size: 16,
                              weight: FontWeight.w600,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            method.desc,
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
            ),

          CheckboxListTile(
            value: _acceptedTerms,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
            title: Wrap(
              children: [
                Text(
                  'I agree to the ',
                  style: ByHanshiTypography.sans(size: 15, color: c.ink),
                ),
                GestureDetector(
                  onTap: () => context.push('/pages/terms'),
                  child: Text(
                    'Terms & Conditions',
                    style: ByHanshiTypography.sans(
                      size: 15,
                      color: c.olive,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
                Text(
                  ' and ',
                  style: ByHanshiTypography.sans(size: 15, color: c.ink),
                ),
                GestureDetector(
                  onTap: () => context.push('/pages/returns'),
                  child: Text(
                    'Refund policy',
                    style: ByHanshiTypography.sans(
                      size: 15,
                      color: c.olive,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submitOrder,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
              child: Text(
                _submitting
                    ? 'Placing your order…'
                    : 'Place order · ${Formatters.inr(cart.totalInr)}',
              ),
            ),
          ),
        ],
      ),
    );

    final summaryColumn = Container(
      color: c.cream,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order Summary (${cart.totalCount})',
            style: ByHanshiTypography.serif(size: 24, color: c.ink),
          ),
          const SizedBox(height: 18),
          for (final item in cart.items) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.title} × ${item.quantity}',
                      style: ByHanshiTypography.sans(size: 15, color: c.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    Formatters.inr(item.lineTotalInr),
                    style: ByHanshiTypography.sans(
                      size: 15,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Divider(color: c.line, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal',
                  style: ByHanshiTypography.sans(size: 15, color: c.muted)),
              Text(Formatters.inr(cart.subtotalInr),
                  style: ByHanshiTypography.sans(size: 15)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Shipping',
                  style: ByHanshiTypography.sans(size: 15, color: c.muted)),
              Text(
                cart.shippingInr == 0
                    ? 'Free'
                    : Formatters.inr(cart.shippingInr),
                style: ByHanshiTypography.sans(size: 15),
              ),
            ],
          ),
          if (cart.discountInr > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Discount',
                    style: ByHanshiTypography.sans(size: 15, color: c.olive)),
                Text('-${Formatters.inr(cart.discountInr)}',
                    style: ByHanshiTypography.sans(size: 15, color: c.olive)),
              ],
            ),
          ],
          Divider(color: c.line, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: ByHanshiTypography.sans(
                  size: 20,
                  weight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
              Text(
                Formatters.inr(cart.totalInr),
                style: ByHanshiTypography.sans(
                  size: 22,
                  weight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 26 : 44,
            bottom: 80,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CHECKOUT',
                style: ByHanshiTypography.eyebrow(color: c.gold, size: 12),
              ),
              const SizedBox(height: 8),
              Text(
                'Complete Your Order',
                style: ByHanshiTypography.serif(
                  size: isMobile ? 34 : 46,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 28),
              if (isStacked)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    summaryColumn,
                    const SizedBox(height: 28),
                    formColumn,
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 17, child: formColumn),
                    SizedBox(width: context.screenWidth * 0.05),
                    Expanded(flex: 10, child: summaryColumn),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutGrid extends StatelessWidget {
  const _CheckoutGrid({
    required this.isMobile,
    required this.left,
    required this.right,
  });

  final bool isMobile;
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(children: [left, right]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 20),
        Expanded(child: right),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: ByHanshiTypography.sans(
              size: 15,
              color: context.colors.ink,
            ),
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }
}

/// Simulated payment gateway handoff screen matching `.payment-launch` in editorial.css.
class PaymentLaunchPage extends ConsumerStatefulWidget {
  const PaymentLaunchPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<PaymentLaunchPage> createState() => _PaymentLaunchPageState();
}

class _PaymentLaunchPageState extends ConsumerState<PaymentLaunchPage> {
  bool _processing = false;

  Future<void> _confirmMimicPayment() async {
    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await ref.read(ordersProvider.notifier).completePayment(widget.orderId);
    if (mounted) {
      context.go('/orders/${widget.orderId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final orderAsync = ref.watch(orderByIdProvider(widget.orderId));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
          child: orderAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (order) {
              if (order == null) {
                return Column(
                  children: [
                    Text(
                      'Order not found',
                      style: ByHanshiTypography.serif(size: 28),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Go Home'),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Text(
                    'SECURE PAYMENT',
                    style: ByHanshiTypography.eyebrow(
                      color: c.olive,
                      size: 11,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Pay ${Formatters.inr(order.totalInr)}',
                    style: ByHanshiTypography.sans(
                      size: 28,
                      weight: FontWeight.w700,
                      letterSpacing: -0.9,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Order ${order.orderNumber} · ${order.paymentMethod}',
                    textAlign: TextAlign.center,
                    style: ByHanshiTypography.sans(
                      size: 15,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Running in Local Mimic Mode (no live payment gateway charged). Tap below to simulate instant payment confirmation.',
                    textAlign: TextAlign.center,
                    style: ByHanshiTypography.sans(
                      size: 13,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _processing ? null : _confirmMimicPayment,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: Text(
                        _processing
                            ? 'Confirming payment…'
                            : 'Complete Payment (${Formatters.inr(order.totalInr)})',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => context.go('/orders/${order.id}'),
                    child: Text(
                      'View order status & pay later',
                      style: ByHanshiTypography.sans(
                        size: 14,
                        color: c.ink,
                      ).copyWith(decoration: TextDecoration.underline),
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
