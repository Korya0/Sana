import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppActionToolbar extends StatelessWidget {
  const AppActionToolbar({
    required this.items,
    super.key,
    this.direction = Axis.horizontal,
    this.spreadHorizontally = false,
    this.width,
    this.height,
  }) : assert(items.length > 0),
       assert(!spreadHorizontally || direction == Axis.horizontal),
       assert(direction != Axis.vertical || height != null);

  final List<Widget> items;
  final Axis direction;
  final bool spreadHorizontally;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final resolvedWidth =
          width ??
          (spreadHorizontally && constraints.hasBoundedWidth
              ? constraints.maxWidth
              : null);
      final shouldSpread =
          spreadHorizontally &&
          (resolvedWidth != null || constraints.hasBoundedWidth);

      return Container(
        width: resolvedWidth,
        height: height,
        decoration: BoxDecoration(
          color: context.color.secondaryScaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppSize.r16),
          boxShadow: [
            BoxShadow(
              color: context.color.dividerColor.withValues(alpha: 0.8),
              blurRadius: AppSize.p12,
              spreadRadius: AppSize.p2,
              offset: Offset(0, AppSize.p4),
            ),
          ],
        ),
        child: Container(
          margin: EdgeInsets.all(AppSize.p4),
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p6,
            vertical: AppSize.p2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.r16),
            border: Border.all(
              width: AppSize.borderWidth,
              color: context.color.dividerColor,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSize.r16),
            child: _ToolbarItemsWidget(
              items: items,
              direction: direction,
              shouldSpread: shouldSpread,
            ),
          ),
        ),
      );
    },
  );
}

class _ToolbarItemsWidget extends StatelessWidget {
  const _ToolbarItemsWidget({
    required this.items,
    required this.direction,
    required this.shouldSpread,
  });

  final List<Widget> items;
  final Axis direction;
  final bool shouldSpread;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        children.add(AppActionToolbarDivider(direction: direction));
      }
      children.add(items[index]);
    }

    return Flex(
      direction: direction,
      mainAxisSize: shouldSpread ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: shouldSpread
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      crossAxisAlignment: direction == Axis.vertical
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: children,
    );
  }
}

class AppActionToolbarDivider extends StatelessWidget {
  const AppActionToolbarDivider({
    required this.direction,
    super.key,
  });

  final Axis direction;

  @override
  Widget build(BuildContext context) => Container(
    width: direction == Axis.horizontal
        ? AppSize.dividerThickness
        : double.infinity,
    height: direction == Axis.horizontal
        ? AppSize.h30
        : AppSize.dividerThickness,
    margin: direction == Axis.horizontal
        ? EdgeInsets.symmetric(horizontal: AppSize.p4)
        : EdgeInsets.symmetric(vertical: AppSize.p4),
    color: context.color.dividerColor,
  );
}
