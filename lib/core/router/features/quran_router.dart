import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';

// Reader route
final List<RouteBase> quranRoutes = [
  GoRoute(
    path: AppRoutes.quranReaderView,
    name: AppRoutes.quranReaderView,
    builder: (context, state) {
      final shortcut = state.extra;
      return QuranView(
        initialShortcut: shortcut is QuranLibraryShortcut ? shortcut : null,
      );
    },
  ),
];
