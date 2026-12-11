import 'package:flutter/material.dart';

class AppSliverList extends StatelessWidget {
  const AppSliverList({
    required this.itemCount,
    required this.itemBuilder,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: padding,
    sliver: SliverList.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    ),
  );
}
