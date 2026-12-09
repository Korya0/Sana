import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_book_details_actions.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_loaded_body.dart';

/// One book's page: what it is, whether its text is saved on the device, and
/// the explicit read/download/delete actions. Nothing is downloaded until the
/// user asks for it — "قراءة" reads online.
class MaktabaBookDetailsView extends StatelessWidget {
  const MaktabaBookDetailsView({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaBookDetailsCubit>(
    create: (_) {
      final cubit = sl<MaktabaBookDetailsCubit>();
      unawaited(cubit.load(bookId));
      return cubit;
    },
    child: const _MaktabaBookDetailsContent(),
  );
}

class _MaktabaBookDetailsContent extends StatelessWidget {
  const _MaktabaBookDetailsContent();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        CommonSliverAppBar(
          title: AppStrings.maktabaBookDetails,
          showBack: true,
          onBackPressed: () => context.pop(),
        ),
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<
              MaktabaBookDetailsCubit,
              MaktabaBookDetailsState
            >(
              builder: (context, state) => switch (state) {
                MaktabaBookDetailsLoaded(
                  :final book,
                  :final isDownloaded,
                  :final hasReadingPosition,
                  :final isBusy,
                  :final actionError,
                ) =>
                  MaktabaBookDetailsLoadedBody(
                    book: book,
                    isDownloaded: isDownloaded,
                    hasReadingPosition: hasReadingPosition,
                    isBusy: isBusy,
                    actionError: actionError,
                    onRead: () => unawaited(readMaktabaBook(context, book)),
                    onDownload: () =>
                        unawaited(downloadMaktabaBook(context, book)),
                    onDelete: () => unawaited(
                      deleteMaktabaBookDownload(context, book),
                    ),
                  ),
                MaktabaBookDetailsError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaBookDetailsCubit>().retry(),
                    ),
                    fillHeight: fillHeight,
                  ),
                ),
                // Details are resolved from the local index; the pushed route
                // animation covers the read, so no loading view flashes.
                MaktabaBookDetailsInitial() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: SizedBox.shrink(),
                ),
                MaktabaBookDetailsLoading() =>
                  const MaktabaBookDetailsSkeleton(),
              },
            );
          },
        ),
      ],
    ),
  );
}
