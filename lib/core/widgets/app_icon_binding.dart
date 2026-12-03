import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/app_icon_variant_resolver.dart';

class AppIconBinding extends StatefulWidget {
  const AppIconBinding({
    required this.child,
    super.key,
    this.service,
    this.deviceBrightness,
  });

  final Widget child;
  final AppIconService? service;
  final Brightness Function()? deviceBrightness;

  @override
  State<AppIconBinding> createState() => _AppIconBindingState();
}

class _AppIconBindingState extends State<AppIconBinding>
    with WidgetsBindingObserver {
  AppIconService? _service;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _service ??= widget.service ?? sl<AppIconService>();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leavesScreen =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
    if (!leavesScreen) return;

    unawaited(_applyResolvedVariant());
  }

  // Applies the variant of the current mode and device theme.
  Future<void> _applyResolvedVariant() async {
    final service = _service;
    if (service == null || !service.isSupported || !mounted) return;

    final variant = AppIconVariantResolver.resolve(
      mode: context.read<ThemeCubit>().currentMode,
      deviceBrightness:
          widget.deviceBrightness?.call() ??
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );

    await service.apply(variant);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
