import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';

// Refreshes the home in place whenever a pushed route (books list, details,
// reader, settings) pops back, so a just-read book reaches the recent row.
class MaktabaHomeRouteRefresh extends StatefulWidget {
  const MaktabaHomeRouteRefresh({required this.child, super.key});

  final Widget child;

  @override
  State<MaktabaHomeRouteRefresh> createState() =>
      MaktabaHomeRouteRefreshState();
}

class MaktabaHomeRouteRefreshState extends State<MaktabaHomeRouteRefresh>
    with RouteAware {
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route == _route) return;
    _unsubscribe();
    _route = route;
    AppRouteObserver.instance.subscribe(this, route);
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  void didPopNext() {
    unawaited(context.read<MaktabaHomeCubit>().load());
  }

  void _unsubscribe() {
    final route = _route;
    if (route != null) AppRouteObserver.instance.unsubscribe(this);
    _route = null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
