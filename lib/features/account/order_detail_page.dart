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
import '../../data/repositories/store_repositories.dart';
import '../../state/store_providers.dart';

/// Exact replica of `.customer-order` + `.customer-order-progress` + `.order-payment-prompt`
/// from editorial.css.
class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final hPad = context.shellHorizontalPadding;
    final isMobile = context.isMobile;
    final isStacked = context.screenWidth <= Breakpoints.accountMobile;
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: EdgeInsets.only(
            left: hPad,
            right: hPad,
            top: isStacked ? 26 : 36,
            bottom: isStacked ? 44 : 64,
          ),
          child: orderAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Unable to load order: $e'),
            data: (order) {
              if (order == null) {
                return Column(
                  children: [
                    Text(
                      'Order not found',
                      style: ByHanshiTypography.serif(size: 32, color: c.ink),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/account'),
                      child: const Text('Back to account'),
                    ),
                  ],
                );
              }

              final mainCol = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!order.paymentPaid &&
                      order.status != OrderStatus.cancelled) ...[
                    Container(
                      padding: EdgeInsets.all(isMobile ? 20 : 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8E8F0),
                        border: Border.all(color: const Color(0xFFD9B5C9)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Flex(
                        direction: isMobile ? Axis.vertical : Axis.horizontal,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: isMobile
                            ? CrossAxisAlignment.stretch
                            : CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PAYMENT PENDING',
                                style: ByHanshiTypography.eyebrow(
                                  color: c.olive,
                                  size: 10,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Complete your payment to confirm dispatch',
                                style: ByHanshiTypography.sans(
                                  size: 18,
                                  weight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                            ],
                          ),
                          if (isMobile) const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () =>
                                context.go('/payment-launch/${order.id}'),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: Text(
                              'Pay ${Formatters.inr(order.totalInr)}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 4-Step Progress Tracker
                  _OrderPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order Status',
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 17 : 18,
                                weight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: order.status == OrderStatus.complete
                                    ? c.statusCompleteBg
                                    : order.status == OrderStatus.cancelled
                                        ? c.statusCancelledBg
                                        : const Color(0xFFF0E1EC),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                order.status.label,
                                style: ByHanshiTypography.sans(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: order.status == OrderStatus.complete
                                      ? c.statusCompleteFg
                                      : order.status == OrderStatus.cancelled
                                          ? c.statusCancelledFg
                                          : const Color(0xFF754468),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _FourStepProgressBar(
                          status: order.status,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: c.line)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  order.status == OrderStatus.complete
                                      ? 'Your ByHanshi ceramics have been delivered!'
                                      : 'Carefully packed and tracked across India.',
                                  style: ByHanshiTypography.sans(
                                    size: 13,
                                    color: c.muted,
                                  ),
                                ),
                              ),
                              if (!AppBackendConfig.isFirebaseActive &&
                                  order.status != OrderStatus.complete &&
                                  order.status != OrderStatus.cancelled)
                                TextButton(
                                  onPressed: () {
                                    ref
                                        .read(ordersProvider.notifier)
                                        .advanceStatus(order.id);
                                    ref.invalidate(orderByIdProvider(orderId));
                                  },
                                  child: const Text('Demo: Advance step →'),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Items List Panel
                  _OrderPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Items in this order',
                              style: ByHanshiTypography.sans(
                                size: isMobile ? 17 : 18,
                                weight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            Text(
                              '${order.items.length} items',
                              style: ByHanshiTypography.sans(
                                size: 12,
                                color: c.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        for (var i = 0; i < order.items.length; i++) ...[
                          if (i > 0) Divider(color: c.line, height: 32),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AdaptiveImage(
                                  path: order.items[i].imagePath,
                                  width: isMobile ? 64 : 80,
                                  height: isMobile ? 76 : 92,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.items[i].title,
                                      style: ByHanshiTypography.sans(
                                        size: 15,
                                        weight: FontWeight.w600,
                                        color: c.ink,
                                      ),
                                    ),
                                    if (order.items[i].variantLabel != null)
                                      Text(
                                        order.items[i].variantLabel!,
                                        style: ByHanshiTypography.sans(
                                          size: 12,
                                          color: c.muted,
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${Formatters.inr(order.items[i].unitPriceInr)} × ${order.items[i].quantity}',
                                      style: ByHanshiTypography.sans(
                                        size: 13,
                                        color: c.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                Formatters.inr(order.items[i].totalInr),
                                style: ByHanshiTypography.sans(
                                  size: 15,
                                  weight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (order.tracking.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _OrderPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shipment Tracking',
                            style: ByHanshiTypography.sans(
                              size: 18,
                              weight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final t in order.tracking) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${t.carrier} · ${t.trackingNumber}',
                                          style: ByHanshiTypography.sans(
                                            size: 13,
                                            weight: FontWeight.w600,
                                            color: c.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          t.statusNote,
                                          style: ByHanshiTypography.sans(
                                            size: 13,
                                            color: c.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.shortDate(t.updatedAt),
                                    style: ByHanshiTypography.sans(
                                      size: 12,
                                      color: c.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );

              final sidebarCol = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OrderPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment & Totals',
                          style: ByHanshiTypography.sans(
                            size: 18,
                            weight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _TotalLine(
                            'Subtotal', Formatters.inr(order.subtotalInr)),
                        _TotalLine(
                          'Shipping',
                          order.shippingInr == 0
                              ? 'Free'
                              : Formatters.inr(order.shippingInr),
                        ),
                        if (order.discountInr > 0)
                          _TotalLine(
                            'Discount',
                            '-${Formatters.inr(order.discountInr)}',
                          ),
                        Container(
                          margin: const EdgeInsets.only(top: 16),
                          padding: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: c.line)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Grand Total',
                                style: ByHanshiTypography.sans(
                                  size: 19,
                                  weight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                              Text(
                                Formatters.inr(order.totalInr),
                                style: ByHanshiTypography.sans(
                                  size: 20,
                                  weight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 20),
                          padding: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: c.line)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Payment method',
                                      style: ByHanshiTypography.sans(
                                        size: 11,
                                        color: c.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      order.paymentMethod,
                                      style: ByHanshiTypography.sans(
                                        size: 13,
                                        weight: FontWeight.w600,
                                        color: c.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: order.paymentPaid
                                      ? const Color(0xFFE4EEE6)
                                      : const Color(0xFFF4EBDB),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  order.paymentPaid ? 'Paid' : 'Pending',
                                  style: ByHanshiTypography.sans(
                                    size: 11,
                                    weight: FontWeight.w600,
                                    color: order.paymentPaid
                                        ? const Color(0xFF356448)
                                        : const Color(0xFF825C2B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _OrderPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Address',
                          style: ByHanshiTypography.sans(
                            size: 18,
                            weight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          order.shippingAddress.fullName,
                          style: ByHanshiTypography.sans(
                            size: 14,
                            weight: FontWeight.w600,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.shippingAddress.line1}\n${order.shippingAddress.line2.isNotEmpty ? '${order.shippingAddress.line2}\n' : ''}${order.shippingAddress.city}, ${order.shippingAddress.state} – ${order.shippingAddress.pincode}\nPhone: ${order.shippingAddress.phone}',
                          style: ByHanshiTypography.sans(
                            size: 14,
                            height: 1.75,
                            color: c.muted,
                          ),
                        ),
                        if (order.note.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(top: 16),
                            padding: const EdgeInsets.only(top: 14),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: c.line)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order note',
                                  style: ByHanshiTypography.sans(
                                    size: 13,
                                    weight: FontWeight.w600,
                                    color: c.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.note,
                                  style: ByHanshiTypography.sans(
                                    size: 13,
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need help with this order?',
                          style: ByHanshiTypography.sans(
                            size: 15,
                            weight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => launchUrl(
                            Uri.parse(BrandConstants.whatsappUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(
                            'Message us on WhatsApp →',
                            style: ByHanshiTypography.sans(
                              size: 13,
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
                            'ORDER DETAILS',
                            style: ByHanshiTypography.eyebrow(
                              color: c.olive,
                              size: 10,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            order.orderNumber,
                            style: ByHanshiTypography.sans(
                              size: isMobile ? 26 : 32,
                              weight: FontWeight.w700,
                              letterSpacing: -0.9,
                              color: c.ink,
                            ),
                          ),
                          Text(
                            'Placed on ${Formatters.orderDate(order.createdAt)}',
                            style: ByHanshiTypography.sans(
                              size: 13,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                      if (isMobile) const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () => context.go('/account'),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: c.line),
                          foregroundColor: c.ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('← Back to orders'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (isStacked)
                    Column(
                      children: [
                        mainCol,
                        const SizedBox(height: 20),
                        sidebarCol,
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 17, child: mainCol),
                        const SizedBox(width: 24),
                        Expanded(flex: 10, child: sidebarCol),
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

class _OrderPanel extends StatelessWidget {
  const _OrderPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(context.isMobile ? 18 : 24),
      decoration: BoxDecoration(
        color: const Color(0xE6FFFAFC),
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _FourStepProgressBar extends StatelessWidget {
  const _FourStepProgressBar({required this.status, required this.isMobile});

  final OrderStatus status;
  final bool isMobile;

  static const _steps = ['Placed', 'Packed', 'In Transit', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final activeIdx = status.progressIndex;
    final circleSize = isMobile ? 28.0 : 34.0;

    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: i == 0
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              color: activeIdx >= i
                                  ? c.olive
                                  : const Color(0xFFE8DCE3),
                            ),
                    ),
                    Container(
                      width: circleSize,
                      height: circleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: activeIdx == i
                            ? c.olive
                            : (activeIdx > i
                                ? const Color(0xFFF0E1E9)
                                : const Color(0xFFFFFAFC)),
                        border: Border.all(
                          color: activeIdx >= i
                              ? c.olive
                              : const Color(0xFFE0D2DA),
                        ),
                        boxShadow: activeIdx == i
                            ? const [
                                BoxShadow(
                                  color: Color(0xFFF0E1E9),
                                  spreadRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        activeIdx > i ? '✓' : '${i + 1}',
                        style: ByHanshiTypography.sans(
                          size: isMobile ? 10 : 12,
                          weight: FontWeight.w600,
                          color: activeIdx == i
                              ? Colors.white
                              : (activeIdx > i ? c.olive : c.muted),
                        ),
                      ),
                    ),
                    Expanded(
                      child: i == _steps.length - 1
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              color: activeIdx > i
                                  ? c.olive
                                  : const Color(0xFFE8DCE3),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  _steps[i],
                  textAlign: TextAlign.center,
                  style: ByHanshiTypography.sans(
                    size: isMobile ? 10 : 12,
                    weight:
                        activeIdx == i ? FontWeight.w700 : FontWeight.w400,
                    color: activeIdx >= i ? c.olive : const Color(0xFF8E7E88),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine(this.label, this.value);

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
          Text(label,
              style: ByHanshiTypography.sans(size: 14, color: c.muted)),
          Text(value,
              style: ByHanshiTypography.sans(size: 14, color: c.ink)),
        ],
      ),
    );
  }
}
