import 'package:flutter/material.dart';
import 'package:sana/core/widgets/app_action_toolbar_container.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';

class AppActionToolbar extends StatelessWidget {
  const AppActionToolbar({
    required this.items,
    super.key,
    this.direction = Axis.horizontal,
    this.shouldSpreadHorizontally = false,
  }) : assert(items.length > 0),
       assert(!shouldSpreadHorizontally || direction == Axis.horizontal);

  final List<Widget> items;
  final Axis direction;
  final bool shouldSpreadHorizontally;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final resolvedWidth =
          shouldSpreadHorizontally && constraints.hasBoundedWidth
          ? constraints.maxWidth
          : null;
      final shouldSpread =
          shouldSpreadHorizontally &&
          (resolvedWidth != null || constraints.hasBoundedWidth);

      return AppActionToolbarContainer(
        width: resolvedWidth,
        child: _ToolbarItems(
          items: items,
          direction: direction,
          shouldSpread: shouldSpread,
        ),
      );
    },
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
