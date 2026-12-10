import 'package:flutter/material.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class TasbeehCardSurface extends StatelessWidget {
  const TasbeehCardSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    child: child,
  );
}
