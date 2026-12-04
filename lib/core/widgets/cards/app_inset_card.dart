import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';

/// App-wide card surface with an inset hairline border (`AppSize.p4` margin)
/// so the outer container edge remains visible around the border.
class AppInsetCard extends StatelessWidget {
  const AppInsetCard({
    required this.child,
    super.key,
    this.padding,
    this.width,
    this.height,
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSize.r16);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color:
            backgroundColor ?? context.color.secondaryScaffoldBackgroundColor,
        borderRadius: radius,
      ),
      child: Container(
        margin: EdgeInsets.all(AppSize.p4),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            width: AppSize.borderWidth,
            color: borderColor ?? context.color.dividerColor,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Padding(
            padding: padding ?? EdgeInsets.all(AppSize.p12),
            child: child,
          ),
        ),
      ),
    );
  }
}
