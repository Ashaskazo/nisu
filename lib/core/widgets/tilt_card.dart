import 'package:flutter/material.dart';

/// Mirrors `[data-tilt]` and `.category-card` 3D perspective pointer tilt from
/// editorial.css and store.js.
class TiltCard extends StatefulWidget {
  const TiltCard({
    super.key,
    required this.child,
    this.maxRotateX = 0.14,
    this.maxRotateY = 0.18,
    this.hoverScale = 1.0,
    this.borderRadius = BorderRadius.zero,
    this.hoverShadowColor = const Color(0x604B2942),
    this.enablePointerTracking = true,
  });

  final Widget child;
  final double maxRotateX;
  final double maxRotateY;
  final double hoverScale;
  final BorderRadius borderRadius;
  final Color hoverShadowColor;
  final bool enablePointerTracking;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  bool _hovered = false;
  Offset _normalized = Offset.zero; // -0.5 .. 0.5

  void _onHover(PointerEvent event, Size size) {
    if (!widget.enablePointerTracking || size.isEmpty) return;
    final nx = (event.localPosition.dx / size.width - 0.5).clamp(-0.5, 0.5);
    final ny = (event.localPosition.dy / size.height - 0.5).clamp(-0.5, 0.5);
    setState(() {
      _hovered = true;
      _normalized = Offset(nx, ny);
    });
  }

  void _onExit(PointerEvent _) {
    setState(() {
      _hovered = false;
      _normalized = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) return widget.child;

    return LayoutBuilder(
      builder: (context, constraints) {
        final rx = _hovered
            ? (widget.enablePointerTracking
                ? _normalized.dy * -widget.maxRotateX
                : widget.maxRotateX * 0.35)
            : 0.0;
        final ry = _hovered
            ? (widget.enablePointerTracking
                ? _normalized.dx * widget.maxRotateY
                : -widget.maxRotateY * 0.5)
            : 0.0;

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0009)
          ..rotateX(rx)
          ..rotateY(ry)
          ..scaleByDouble(
            _hovered ? widget.hoverScale : 1.0,
            _hovered ? widget.hoverScale : 1.0,
            1.0,
            1.0,
          );

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onHover: (e) => _onHover(e, constraints.biggest),
          onExit: _onExit,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            transform: matrix,
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: widget.hoverShadowColor,
                        blurRadius: 38,
                        spreadRadius: -14,
                        offset: const Offset(14, 22),
                      ),
                    ]
                  : const [],
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}
