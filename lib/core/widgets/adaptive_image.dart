import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Displays either a bundled local asset (`assets/...`) or a network image
/// (e.g., Firebase Storage URL) with the ByHanshi blush placeholder.
class AdaptiveImage extends StatelessWidget {
  const AdaptiveImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.semanticLabel,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;
  final String? semanticLabel;

  bool get _isNetwork =>
      path.startsWith('http://') || path.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final bg = context.colors.imageBg;
    if (path.isEmpty) {
      return Container(width: width, height: height, color: bg);
    }

    if (_isNetwork) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        semanticLabel: semanticLabel,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return Container(width: width, height: height, color: bg);
        },
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: bg,
          alignment: Alignment.center,
          child: Icon(Icons.image_outlined, color: context.colors.muted),
        ),
      );
    }

    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: bg,
        alignment: Alignment.center,
        child: Icon(Icons.image_outlined, color: context.colors.muted),
      ),
    );
  }
}
