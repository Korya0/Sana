import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_item_tile.dart';

class ZakatItemsGrid extends StatelessWidget {
  const ZakatItemsGrid({required this.tiles, super.key});

  final List<ZakatItemTile> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 2;
        final rows = <Widget>[];

        for (var i = 0; i < tiles.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var j = 0; j < columns; j++) {
            final index = i + j;
            if (j > 0) rowChildren.add(AppGap.w(AppSize.p12));
            if (index < tiles.length) {
              rowChildren.add(Expanded(child: tiles[index]));
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
          if (i + columns < tiles.length) {
            rows.add(AppGap.h(AppSize.p12));
          }
        }

        return Column(children: rows);
      },
    );
  }
}
