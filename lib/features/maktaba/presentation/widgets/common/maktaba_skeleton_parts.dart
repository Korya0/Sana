import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Shimmering placeholders shown while a Maktaba screen loads. Every skeleton
// mirrors the real layout, so the switch from loading to content keeps the same
// rhythm instead of jumping from a spinner to a full page.

// Text placeholder with a pill radius
Widget maktabaSkeletonLine({double width = 120, double height = 12}) => Bone(
  width: width,
  height: height,
  uniRadius: height / 2,
);

// Block placeholder such as a cover or an icon
Widget maktabaSkeletonBlock({
  double? width,
  double? height,
  double radius = 12,
}) => Bone(
  width: width,
  height: height,
  borderRadius: BorderRadius.circular(radius),
);

// Wraps a sliver tree so only the bones shimmer; the cards keep their real
// surface, border and radius.
class MaktabaSkeletonSliver extends StatelessWidget {
  const MaktabaSkeletonSliver({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Skeletonizer.sliver(
    ignoreContainers: true,
    child: child,
  );
}
