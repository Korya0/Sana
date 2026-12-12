import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_books_view.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

// The feature has two routes: the books screen and the reader.
final List<RouteBase> maktabaRoutes = [
  GoRoute(
    path: AppRoutes.maktabaView,
    name: AppRoutes.maktabaView,
    builder: (context, state) => const MaktabaBooksView(),
  ),
  GoRoute(
    path: AppRoutes.maktabaReaderView,
    name: AppRoutes.maktabaReaderView,
    // A link without a book id has nothing to open: it goes to the shelf.
    redirect: (context, state) =>
        (state.pathParameters[AppRoutes.maktabaBookIdParam] ?? '').isEmpty
        ? AppRoutes.maktabaView
        : null,
    builder: (context, state) {
      final query = state.uri.queryParameters;
      return MaktabaReaderView(
        bookId: state.pathParameters[AppRoutes.maktabaBookIdParam]!,
        section: query[AppRoutes.maktabaSectionParam],
        sectionNumber: int.tryParse(
          query[AppRoutes.maktabaSectionNumberParam] ?? '',
        ),
        offset: double.tryParse(query[AppRoutes.maktabaOffsetParam] ?? ''),
      );
    },
  ),
];
