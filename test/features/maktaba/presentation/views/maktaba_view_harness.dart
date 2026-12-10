import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_image_cache.dart';
import 'package:toastification/toastification.dart';

/// Pumps a maktaba screen inside the app theme, RTL, and a fixed phone size.
Future<void> pumpMaktabaView(
  WidgetTester tester,
  Widget view, {
  Size size = const Size(400, 900),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  MaktabaCoverImageCache.clear();

  await tester.pumpWidget(
    ToastificationWrapper(
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => _wrap(context, child, textScaler),
        home: view,
      ),
    ),
  );
  await _settleFirstFrame(tester);
}

/// Pumps a go_router app, used when the screen pushes or pops routes.
Future<void> pumpMaktabaRouter(
  WidgetTester tester,
  GoRouter router, {
  Size size = const Size(400, 900),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  MaktabaCoverImageCache.clear();

  await tester.pumpWidget(
    ToastificationWrapper(
      child: MaterialApp.router(
        theme: AppTheme.light,
        builder: (context, child) => _wrap(context, child, textScaler),
        routerConfig: router,
      ),
    ),
  );
  await _settleFirstFrame(tester);
}

Widget _wrap(BuildContext context, Widget? child, TextScaler textScaler) {
  AppSize.init(context);
  return MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: textScaler, disableAnimations: true),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
  );
}

// Avoids pumpAndSettle so animated loading views do not time out.
Future<void> _settleFirstFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
