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
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
