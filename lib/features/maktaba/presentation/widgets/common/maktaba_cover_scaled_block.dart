import 'package:flutter/material.dart';

// Wraps one text block so it shrinks to fit instead of overflowing the
// fixed cover height when the system text scaler grows.
class MaktabaCoverScaledBlock extends StatelessWidget {
  const MaktabaCoverScaledBlock({
    required this.width,
    required this.alignment,
    required this.child,
    super.key,
  });

  final double width;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final constrained = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    );
    // The app pins the text scaler to 1, where the fitted scale is always
    // exactly 1: skip the double layout and keep the fitted path only for
    // embeddings (tests) that scale text.
    if (MediaQuery.textScalerOf(context).scale(1) == 1) return constrained;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: constrained,
    );
  }
}
