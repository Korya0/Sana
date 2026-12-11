import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Future: add a contact-us action here when the support section ships.
class StartupFailureApp extends StatefulWidget {
  const StartupFailureApp({
    required this.onRetry,
    required this.onInitialized,
    super.key,
  });

  final Future<bool> Function() onRetry;
  final VoidCallback onInitialized;

  @override
  State<StartupFailureApp> createState() => _StartupFailureAppState();
}

class _StartupFailureAppState extends State<StartupFailureApp> {
  bool _retrying = false;

  Future<void> _handleRetry() async {
    if (_retrying) return;
    setState(() => _retrying = true);

    final initialized = await widget.onRetry();
    if (!mounted) return;

    if (initialized) {
      setState(() => _retrying = false);
      widget.onInitialized();
      return;
    }
    setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final errorState = AppStateView.error(
      message: AppStrings.startupFailureMessage,
      onRetry: _handleRetry,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: const Locale(AppConstants.arLocaleCode),
      supportedLocales: const [Locale(AppConstants.arLocaleCode)],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        AppSize.init(context);
        return context.preventTextScaling(
          context.systemUiOverlay(child ?? const SizedBox.shrink()),
        );
      },
      home: Scaffold(
        body: SafeArea(
          // Below MaterialApp so scaled tokens are initialized first.
          child: Builder(
            builder: (context) => Padding(
              // Bottom clearance: sbp token inside the gesture inset.
              padding: EdgeInsets.only(bottom: AppSize.sbp),
              child: _retrying
                  ? Skeletonizer(
                      // Static skeleton under reduce motion
                      effect: context.shouldReduceMotion
                          ? SolidColorEffect(color: context.color.dividerColor)
                          : null,
                      child: IgnorePointer(child: errorState),
                    )
                  : errorState,
            ),
          ),
        ),
      ),
    );
  }
}
