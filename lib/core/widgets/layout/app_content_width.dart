import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';

/// Caps content at the reading width ([maxContentWidth]) and centers it
/// horizontally on wider surfaces; on phones the child simply takes the
/// full available width.
///
/// The single home of the content-width cap: every screen that used to
/// hand-write `Align`/`Center` + `ConstrainedBox(maxWidth: w640)` goes
/// through here instead. `heightFactor: 1` shrink-wraps the height, so
/// bounded-height hosts (the toast overlay) are unaffected; hosts that
/// want vertical centering keep their own `Center` around this widget.
class AppContentWidth extends StatelessWidget {
  const AppContentWidth({required this.child, super.key});

  final Widget child;

  // The cap itself, exposed for layout math that needs the value without
  // a widget (sliver padding calculations).
  static double get maxContentWidth => AppSize.w640;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxContentWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
