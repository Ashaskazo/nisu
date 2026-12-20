import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'adaptive_image.dart';

/// Shared GlobalKey for the header bag icon so `flyToBag` can target it from anywhere.
final GlobalKey headerBagIconKey = GlobalKey(debugLabel: 'header-bag-icon');

/// Replicates `flyToBag()` from store.js using a Flutter OverlayEntry.
abstract final class FlyToBagOverlay {
  static void fly({
    required BuildContext context,
    required GlobalKey? sourceKey,
    required String imagePath,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) return;

    final overlay = Overlay.maybeOf(context);
    final sourceBox =
        sourceKey?.currentContext?.findRenderObject() as RenderBox?;
    final targetBox =
        headerBagIconKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null || sourceBox == null || targetBox == null) return;
    if (!sourceBox.attached || !targetBox.attached) return;

    final sourceTopLeft = sourceBox.localToGlobal(Offset.zero);
    final sourceSize = sourceBox.size;
    final targetCenter = targetBox.localToGlobal(
      Offset(targetBox.size.width / 2, targetBox.size.height / 2),
    );

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingProductFlight(
        startRect: sourceTopLeft & sourceSize,
        targetCenter: targetCenter,
        imagePath: imagePath,
        onComplete: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );
    overlay.insert(entry);
  }
}

class _FlyingProductFlight extends StatefulWidget {
  const _FlyingProductFlight({
    required this.startRect,
    required this.targetCenter,
    required this.imagePath,
    required this.onComplete,
  });

  final Rect startRect;
  final Offset targetCenter;
  final String imagePath;
  final VoidCallback onComplete;

  @override
  State<_FlyingProductFlight> createState() => _FlyingProductFlightState();
}

class _FlyingProductFlightState extends State<_FlyingProductFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dxTotal = widget.targetCenter.dx - widget.startRect.center.dx;
    final dyTotal = widget.targetCenter.dy - widget.startRect.center.dy;
    const curve = Cubic(0.4, 0.0, 0.2, 1.0);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = curve.transform(_controller.value);
          // Lifted parabolic arc matching store.js midpoint `-120px`
          final arcLift = -110.0 * math.sin(math.pi * t);
          final dx = dxTotal * t;
          final dy = dyTotal * t + arcLift;
          final scale = t < 0.45
              ? 1.0 - (0.45 * (t / 0.45))
              : 0.55 - (0.48 * ((t - 0.45) / 0.55));
          final opacity = t < 0.7 ? 1.0 : (1.0 - (t - 0.7) / 0.3).clamp(0.0, 1.0);
          final rotY = -1.6 * t;
          final rotZ = t < 0.45 ? -0.14 * (t / 0.45) : 0.2 * ((t - 0.45) / 0.55);

          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(rotY)
            ..rotateZ(rotZ);

          return Stack(
            children: [
              Positioned(
                left: widget.startRect.left + dx,
                top: widget.startRect.top + dy,
                width: widget.startRect.width,
                height: widget.startRect.height,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: Transform(
                      transform: matrix,
                      alignment: Alignment.center,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x554B2942),
                              blurRadius: 36,
                              offset: Offset(0, 16),
                            ),
                          ],
                        ),
                        child: AdaptiveImage(
                          path: widget.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
