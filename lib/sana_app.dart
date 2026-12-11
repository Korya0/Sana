import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/theme/app_scroll_behavior.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_icon_binding.dart';

class SanaApp extends StatelessWidget {
  const SanaApp({required this.iconService, super.key});

  final AppIconService iconService;

  // Builds app
  @override
  Widget build(BuildContext context) => BlocProvider<ThemeCubit>.value(
    value: sl<ThemeCubit>(),

    // App shell (theme state)
    child: BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) => AppIconBinding(
        service: iconService,
        child: MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,

          // Theme
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: state.mode,

          // Locale
          locale: const Locale(AppConstants.arLocaleCode),
          supportedLocales: const [Locale(AppConstants.arLocaleCode)],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // Router
          routerConfig: AppRouter.router,

          // Scroll
          scrollBehavior: const AppScrollBehavior(),

          // App wrapper
          builder: (context, child) {
            // Init sizes
            AppSize.init(context);

            // Dismiss keyboard
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => context.unfocus(),

              // System bar color
              child: context.systemUiOverlay(
                // Fixed text scale
                context.preventTextScaling(child ?? const SizedBox.shrink()),
              ),
            );
          },
        ),
      ),
    ),
  );
}
