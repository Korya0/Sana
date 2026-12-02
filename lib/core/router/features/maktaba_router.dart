import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_book_details_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_books_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_home_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_my_books_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_search_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_settings_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_surahs_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';

// Standalone routes
final List<RouteBase> maktabaRoutes = [
  // Library home
  GoRoute(
    path: AppRoutes.maktabaView,
    name: AppRoutes.maktabaView,
    builder: (context, state) => const MaktabaHomeView(),
  ),

  // Books of one category
  GoRoute(
    path: AppRoutes.maktabaBooksView,
    name: AppRoutes.maktabaBooksView,
    builder: (context, state) => MaktabaBooksView(
      categoryKey: state.pathParameters[AppRoutes.categoryParam] ?? '',
    ),
  ),

  // Book details
  GoRoute(
    path: AppRoutes.maktabaBookDetailsView,
    name: AppRoutes.maktabaBookDetailsView,
    builder: (context, state) => MaktabaBookDetailsView(
      bookId: state.pathParameters[AppRoutes.bookIdParam] ?? '',
    ),
  ),

  // Library search
  GoRoute(
    path: AppRoutes.maktabaSearchView,
    name: AppRoutes.maktabaSearchView,
    builder: (context, state) => const MaktabaSearchView(),
  ),

  // Downloaded books
  GoRoute(
    path: AppRoutes.maktabaMyBooksView,
    name: AppRoutes.maktabaMyBooksView,
    builder: (context, state) => const MaktabaMyBooksView(),
  ),

  // Library settings
  GoRoute(
    path: AppRoutes.maktabaSettingsView,
    name: AppRoutes.maktabaSettingsView,
    builder: (context, state) => const MaktabaSettingsView(),
  ),

  // Tafsir surah list
  GoRoute(
    path: AppRoutes.maktabaTafsirSurahsView,
    name: AppRoutes.maktabaTafsirSurahsView,
    builder: (context, state) => MaktabaTafsirSurahsView(
      slug: state.pathParameters[AppRoutes.tafsirSlugParam] ?? '',
    ),
  ),

  // Tafsir reader
  GoRoute(
    path: AppRoutes.maktabaTafsirView,
    name: AppRoutes.maktabaTafsirView,
    builder: (context, state) => MaktabaTafsirView(
      slug: state.pathParameters[AppRoutes.tafsirSlugParam] ?? '',
      surah:
          int.tryParse(
            state.pathParameters[AppRoutes.surahNumberParam] ?? '',
          ) ??
          1,
    ),
  ),

  // Book reader
  GoRoute(
    path: AppRoutes.maktabaReaderView,
    name: AppRoutes.maktabaReaderView,
    builder: (context, state) => MaktabaReaderView(
      bookId: state.pathParameters[AppRoutes.bookIdParam] ?? '',
    ),
  ),
];
