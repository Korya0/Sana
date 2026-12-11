import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';

class AppStateReveal extends StatefulWidget {
  const AppStateReveal({
    required this.animation,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  State<AppStateReveal> createState() => _AppStateRevealState();
}

class _AppStateRevealState extends State<AppStateReveal> {
  late Animation<Offset> _position;

  @override
  void initState() {
    super.initState();
    _position = _slideTween(widget.animation);
  }

  @override
  void didUpdateWidget(covariant AppStateReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _position = _slideTween(widget.animation);
    }
  }

  // Built once per animation (not per build) and driven by the caller's
  // animation, so the reveal costs no saveLayer and no per-frame allocation
  // beyond the framework's own transition widgets.
  Animation<Offset> _slideTween(Animation<double> animation) => Tween<Offset>(
    begin: const Offset(0, AppConstants.revealSlideFraction),
    end: Offset.zero,
  ).animate(animation);

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: widget.animation,
    child: SlideTransition(position: _position, child: widget.child),
  );
}
