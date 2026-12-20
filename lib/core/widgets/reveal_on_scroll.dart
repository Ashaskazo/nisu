import 'package:flutter/material.dart';

/// Mirrors `.motion-ready [data-reveal]` 3D tilt-up entrance animation from editorial.css.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    const curve = Cubic(0.22, 1.0, 0.36, 1.0);
    _opacity = CurvedAnimation(parent: _controller, curve: curve);
    _progress = CurvedAnimation(parent: _controller, curve: curve);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _progress.value;
        final dy = 48.0 * (1.0 - t);
        final rotX = 0.22 * (1.0 - t);
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..translateByDouble(0.0, dy, 0.0, 1.0)
          ..rotateX(rotX);

        return Opacity(
          opacity: _opacity.value,
          child: Transform(
            transform: matrix,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
