import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/constants/brand_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/adaptive_image.dart';
import '../../state/store_providers.dart';

/// Matches `.bag-layout`, `.bag-item`, `.summary-card`, `.coupon-form`, and
/// `.cart-reminder-choice` from store.css and editorial.css.
class BagPage extends ConsumerStatefulWidget {
  const BagPage({super.key});

  @override
  ConsumerState<BagPage> createState() => _BagPageState();
}

class _BagPageState extends ConsumerState<BagPage> {
  final _couponCtrl = TextEditingController();
  final _reminderCtrl = TextEditingController();
  String? _couponError;
  String? _recoveryToken;

  @override
  void dispose() {
    _couponCtrl.dispose();
    _reminderCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final err =
        await ref.read(cartProvider.notifier).applyCoupon(_couponCtrl.text);
    setState(() => _couponError = err);
  }

  Future<void> _saveBagReminder() async {
    final contact = _reminderCtrl.text.trim();
    if (contact.isEmpty) return;
    final token =
        await ref.read(cartProvider.notifier).createRecoveryToken(contact);
    setState(() => _recoveryToken = token);
    ref
        .read(toastProvider.notifier)
        .show('Saved bag recovery link for $contact.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isStacked = context.screenWidth <= Breakpoints.tablet;
    final cart = ref.watch(cartProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.maxShellWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isMobile ? 28 : 44,
            bottom: isMobile ? 50 : 90,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SHOPPING BAG',
                style: ByHanshiTypography.eyebrow(color: c.gold, size: 12),
              ),
              const SizedBox(height: 10),
              Text(
                'Your Bag',
                style: ByHanshiTypography.serif(
                  size: isMobile ? 36 : 48,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 28),
              if (cart.items.isEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 64),
                  decoration: BoxDecoration(border: Border.all(color: c.line)),
                  child: Column(
                    children: [
                      Text(
                        'Your bag is currently empty',
                        textAlign: TextAlign.center,
                        style: ByHanshiTypography.serif(size: 32, color: c.ink),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Explore our thoughtful ceramics, mugs, bowls, and curated combos.',
                        textAlign: TextAlign.center,
                        style: ByHanshiTypography.sans(
                          size: 16,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.go('/shop'),
                        child: const Text('Start shopping'),
                      ),
                    ],
                  ),
                )
              else ...[
                // Free shipping progress banner
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: c.cream,
                    border: Border(
                      left: BorderSide(color: c.olive, width: 3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cart.remainingForFreeShipping == 0
                            ? 'You have unlocked free shipping across India!'
                            : 'Add ${Formatters.inr(cart.remainingForFreeShipping)} more for free shipping across India (orders ₹${BrandConstants.freeShippingThresholdInr}+).',
                        style: ByHanshiTypography.sans(
                          size: 14,
                          weight: FontWeight.w500,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (cart.subtotalInr /
                                  BrandConstants.freeShippingThresholdInr)
                              .clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: c.line,
                          valueColor: AlwaysStoppedAnimation(c.olive),
                        ),
                      ),
                    ],
                  ),
                ),

                if (isStacked)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BagItemsList(cart: cart, isMobile: isMobile),
                      const SizedBox(height: 30),
                      _BagSummaryCard(
                        cart: cart,
                        couponCtrl: _couponCtrl,
                        couponError: _couponError,
                        reminderCtrl: _reminderCtrl,
                        recoveryToken: _recoveryToken,
                        onApplyCoupon: _applyCoupon,
                        onSaveReminder: _saveBagReminder,
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 17,
                        child: _BagItemsList(cart: cart, isMobile: isMobile),
                      ),
                      SizedBox(width: context.screenWidth * 0.05),
                      Expanded(
                        flex: 10,
                        child: _BagSummaryCard(
                          cart: cart,
                          couponCtrl: _couponCtrl,
                          couponError: _couponError,
                          reminderCtrl: _reminderCtrl,
                          recoveryToken: _recoveryToken,
                          onApplyCoupon: _applyCoupon,
                          onSaveReminder: _saveBagReminder,
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BagItemsList extends ConsumerWidget {
  const _BagItemsList({required this.cart, required this.isMobile});

  final CartState cart;
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;

    return Column(
      children: [
        for (var i = 0; i < cart.items.length; i++)
          Container(
            padding: EdgeInsets.only(
              top: i == 0 ? 0 : 24,
              bottom: 24,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () =>
                      context.go('/products/${cart.items[i].slug}'),
                  child: SizedBox(
                    width: isMobile ? 83 : 100,
                    height: isMobile ? 83 : 100,
                    child: AdaptiveImage(
                      path: cart.items[i].imagePath,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: isMobile ? 16 : 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            context.go('/products/${cart.items[i].slug}'),
                        child: Text(
                          cart.items[i].title,
                          style: ByHanshiTypography.sans(
                            size: isMobile ? 14 : 16,
                            weight: FontWeight.w500,
                            height: 1.5,
                            color: c.ink,
                          ),
                        ),
                      ),
                      if (cart.items[i].variantLabel != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          cart.items[i].variantLabel!,
                          style: ByHanshiTypography.sans(
                            size: 13,
                            color: c.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        Formatters.inr(cart.items[i].unitPriceInr),
                        style: ByHanshiTypography.sans(
                          size: 16,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: c.line),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  constraints: const BoxConstraints(
                                    minWidth: 34,
                                    minHeight: 34,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.remove, size: 15),
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .updateQuantity(
                                        cart.items[i].key,
                                        cart.items[i].quantity - 1,
                                      ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text(
                                    '${cart.items[i].quantity}',
                                    style: ByHanshiTypography.sans(
                                      size: 14,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  constraints: const BoxConstraints(
                                    minWidth: 34,
                                    minHeight: 34,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.add, size: 15),
                                  onPressed: cart.items[i].quantity <
                                          cart.items[i].maxStock
                                      ? () => ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                            cart.items[i].key,
                                            cart.items[i].quantity + 1,
                                          )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref
                                .read(cartProvider.notifier)
                                .removeItem(cart.items[i].key),
                            child: Text(
                              'Remove',
                              style: ByHanshiTypography.sans(
                                size: 14,
                                color: c.muted,
                              ).copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  Formatters.inr(cart.items[i].lineTotalInr),
                  style: ByHanshiTypography.sans(
                    size: 16,
                    weight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BagSummaryCard extends ConsumerWidget {
  const _BagSummaryCard({
    required this.cart,
    required this.couponCtrl,
    required this.couponError,
    required this.reminderCtrl,
    required this.recoveryToken,
    required this.onApplyCoupon,
    required this.onSaveReminder,
  });

  final CartState cart;
  final TextEditingController couponCtrl;
  final String? couponError;
  final TextEditingController reminderCtrl;
  final String? recoveryToken;
  final VoidCallback onApplyCoupon;
  final VoidCallback onSaveReminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;

    return Container(
      color: c.cream,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order Summary',
            style: ByHanshiTypography.serif(size: 25, color: c.ink),
          ),
          const SizedBox(height: 20),
          _SummaryRow('Subtotal', Formatters.inr(cart.subtotalInr)),
          _SummaryRow(
            'Shipping',
            cart.shippingInr == 0
                ? 'Free'
                : Formatters.inr(cart.shippingInr),
          ),
          if (cart.appliedCoupon != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Promo (${cart.appliedCoupon!.code})',
                      style: ByHanshiTypography.sans(
                        size: 15,
                        color: c.olive,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () =>
                          ref.read(cartProvider.notifier).removeCoupon(),
                      child: Icon(Icons.close, size: 15, color: c.muted),
                    ),
                  ],
                ),
                Text(
                  '-${Formatters.inr(cart.discountInr)}',
                  style: ByHanshiTypography.sans(
                    size: 15,
                    weight: FontWeight.w600,
                    color: c.olive,
                  ),
                ),
              ],
            ),
          ],

          // Coupon Form (`.coupon-form`)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 20),
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: couponCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          hintText: 'Promo code (try HANSHI10)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: onApplyCoupon,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: c.ink),
                        foregroundColor: c.ink,
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                if (couponError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    couponError!,
                    style: ByHanshiTypography.sans(
                      size: 13,
                      color: c.statusCancelledFg,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: ByHanshiTypography.sans(
                    size: 20,
                    weight: FontWeight.w600,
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
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: () => context.go('/checkout'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
              child: const Text('Proceed to checkout'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tax included. Free delivery on ₹999+ across India.',
            textAlign: TextAlign.center,
            style: ByHanshiTypography.sans(size: 13, color: c.muted),
          ),

          // Bag Recovery Reminder (`.cart-reminder-choice`)
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Save bag for later on WhatsApp / Email',
                  style: ByHanshiTypography.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: reminderCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Phone or email',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onSaveReminder,
                      child: const Text('Save link'),
                    ),
                  ],
                ),
                if (recoveryToken != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () =>
                        context.go('/cart-recovery/$recoveryToken'),
                    child: Text(
                      'Recovery link ready: /cart-recovery/$recoveryToken (tap to test)',
                      style: ByHanshiTypography.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: c.olive,
                      ).copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: ByHanshiTypography.sans(size: 16, color: c.muted),
          ),
          Text(
            value,
            style: ByHanshiTypography.sans(
              size: 16,
              weight: FontWeight.w500,
              color: c.ink,
            ),
          ),
        ],
      ),
    );
  }
}
