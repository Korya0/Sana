import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';

const _locale = Locale(AppConstants.arLocaleCode);
const _supportedLocales = [_locale];
const _delegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

// Mirrors the SanaApp builder treatment, then applies any extra builder
// on top so per-site MediaQuery/provider logic keeps working unchanged.
Widget _build(
  BuildContext context,
  Widget? child,
  TransitionBuilder? extra,
) {
  AppSize.init(context);
  final wrapped = Directionality(
    textDirection: TextDirection.rtl,
    child: child ?? const SizedBox.shrink(),
  );
  return extra?.call(context, wrapped) ?? wrapped;
}

/// Plain test app mirroring the shipped `ar` locale configuration.
Widget localeApp({
  Widget? home,
  ThemeData? theme,
  ThemeData? darkTheme,
  ThemeMode? themeMode,
  TransitionBuilder? builder,
  List<NavigatorObserver> navigatorObservers = const <NavigatorObserver>[],
}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  darkTheme: darkTheme,
  themeMode: themeMode,
  locale: _locale,
  supportedLocales: _supportedLocales,
  localizationsDelegates: _delegates,
  navigatorObservers: navigatorObservers,
  builder: (context, child) => _build(context, child, builder),
  home: home,
);

/// Router variant of [localeApp] with the same locale treatment.
Widget localeAppRouter({
  required RouterConfig<Object> routerConfig,
  ThemeData? theme,
  ThemeData? darkTheme,
  ThemeMode? themeMode,
  TransitionBuilder? builder,
}) => MaterialApp.router(
  theme: theme ?? AppTheme.light,
  darkTheme: darkTheme,
  themeMode: themeMode,
  locale: _locale,
  supportedLocales: _supportedLocales,
  localizationsDelegates: _delegates,
  builder: (context, child) => _build(context, child, builder),
  routerConfig: routerConfig,
);
