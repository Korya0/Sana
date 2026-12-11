import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class AppActionToolbarContainer extends StatelessWidget {
  const AppActionToolbarContainer({
    required this.child,
    super.key,
    this.width,
    this.height,
  });

  final Widget child;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: width,
    height: height,
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p6,
      vertical: AppSize.p2,
    ),
    child: child,
  );
}
