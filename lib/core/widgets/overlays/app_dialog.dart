import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.child,
    super.key,
    this.elevation,
  });

  final Widget child;
  final double? elevation;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double? elevation,
  }) => showDialog<T>(
    context: context,
    animationStyle: AppOverlayMotion.dialogAnimationStyle(context),
    builder: (dialogContext) => AppDialog(
      elevation: elevation,
      child: builder(dialogContext),
    ),
  );

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.color.secondaryScaffoldBackgroundColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSize.r16),
    ),
    insetPadding: EdgeInsets.symmetric(horizontal: AppSize.p24),
    elevation: elevation,
    child: child,
  );
}
