import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/storefront_shell.dart';
import '../../state/store_providers.dart';

/// Matches `.cart-recovery` private bag recovery page from editorial.css.
class CartRecoveryPage extends ConsumerStatefulWidget {
  const CartRecoveryPage({super.key, required this.token});

  final String token;

  @override
  ConsumerState<CartRecoveryPage> createState() => _CartRecoveryPageState();
}

class _CartRecoveryPageState extends ConsumerState<CartRecoveryPage> {
  int? _restoredCount;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final count = await ref
        .read(cartProvider.notifier)
        .restoreFromRecoveryToken(widget.token);
    if (mounted) {
      setState(() {
        _restoredCount = count;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Text(
                      'BAG RECOVERY',
                      style: ByHanshiTypography.eyebrow(
                        color: c.gold,
                        size: 12,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      (_restoredCount ?? 0) > 0
                          ? 'Your saved bag is ready'
                          : 'This recovery link has expired',
                      textAlign: TextAlign.center,
                      style: ByHanshiTypography.serif(size: 42, color: c.ink),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      (_restoredCount ?? 0) > 0
                          ? 'We restored $_restoredCount saved ceramic item(s) back into your shopping bag.'
                          : 'No active saved bag was found for this link, but you can explore all collections in our shop.',
                      textAlign: TextAlign.center,
                      style: ByHanshiTypography.sans(
                        size: 17,
                        height: 1.8,
                        color: c.muted,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: () => context.go(
                        (_restoredCount ?? 0) > 0 ? '/bag' : '/shop',
                      ),
                      child: Text(
                        (_restoredCount ?? 0) > 0
                            ? 'View my bag'
                            : 'Explore Shop',
                      ),
                    ),
                    const SizedBox(height: 20),
                    EditorialTextLink(
                      label: 'Continue browsing',
                      onTap: () => context.go('/shop'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
