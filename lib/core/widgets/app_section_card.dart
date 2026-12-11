import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class AppSectionCard extends StatelessWidget {
  const AppSectionCard({required this.child, super.key, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    padding: padding ?? EdgeInsets.all(AppSize.p16),
    child: child,
  );
}
