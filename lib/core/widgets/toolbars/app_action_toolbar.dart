import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/cards/app_inset_card.dart';

class AppActionToolbar extends StatelessWidget {
  const AppActionToolbar({
    required this.items,
    super.key,
    this.direction = Axis.horizontal,
    this.shouldSpreadHorizontally = false,
    this.width,
    this.height,
  }) : assert(items.length > 0),
       assert(!shouldSpreadHorizontally || direction == Axis.horizontal),
       assert(direction != Axis.vertical || height != null);

  final List<Widget> items;
  final Axis direction;
  final bool shouldSpreadHorizontally;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final resolvedWidth =
          width ??
          (shouldSpreadHorizontally && constraints.hasBoundedWidth
              ? constraints.maxWidth
              : null);
      final shouldSpread =
          shouldSpreadHorizontally &&
          (resolvedWidth != null || constraints.hasBoundedWidth);

      return AppActionToolbarContainer(
        width: resolvedWidth,
        height: height,
        child: _ToolbarItems(
          items: items,
          direction: direction,
          shouldSpread: shouldSpread,
        ),
      );
    },
  );
}

/// Shared bordered container used by [AppActionToolbar] and multi-row grid
/// panels that adopt the same inset-hairline frame.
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

class _ToolbarItems extends StatelessWidget {
  const _ToolbarItems({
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
