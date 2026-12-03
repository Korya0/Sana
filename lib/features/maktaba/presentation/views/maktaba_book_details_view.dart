import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/buttons/app_secondary_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';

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

  // Reads online when the text is not saved; the reader decides which source
  // to use, so a saved book keeps working offline.
  Future<void> _read(BuildContext context, BookEntity book) async {
    await MaktabaNavigation.openReader(context, book);
    if (!context.mounted) return;
    await context.read<MaktabaBookDetailsCubit>().refreshPosition();
  }

  // Asks before a large download — every tafsir is a whole-book download —
  // then starts it
  Future<void> _download(BuildContext context, BookEntity book) async {
    final isTafsir = book.kind == BookKind.tafsir;
    if (isTafsir || book.sizeKb > MaktabaConstants.largeBookKb) {
      final confirmed = await CustomConfirmationDialog.show(
        context: context,
        title: isTafsir
            ? AppStrings.maktabaTafsirDownloadTitle
            : AppStrings.maktabaLargeBookTitle,
        message: isTafsir
            ? AppStrings.maktabaTafsirDownloadMessage(book.title)
            : AppStrings.maktabaLargeBookMessage(
                book.title,
                maktabaSizeLabel(book.sizeKb),
              ),
        confirmText: AppStrings.maktabaDownload,
        cancelText: AppStrings.cancel,
      );
      if (confirmed != true || !context.mounted) return;
    }
    if (!context.mounted) return;
    await context.read<MaktabaBookDetailsCubit>().download();
  }

  // Removes the saved text after a confirmation; the reading position stays
  Future<void> _deleteDownload(
    BuildContext context,
    BookEntity book,
  ) async {
    final confirmed = await CustomConfirmationDialog.show(
      context: context,
      title: AppStrings.maktabaDeleteDownloadTitle,
      message: AppStrings.maktabaDeleteDownloadMessage(book.title),
      confirmText: AppStrings.maktabaDeleteDownload,
      cancelText: AppStrings.cancel,
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<MaktabaBookDetailsCubit>().deleteDownload();
  }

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
                  _loaded(
                    context,
                    book: book,
                    isDownloaded: isDownloaded,
                    hasReadingPosition: hasReadingPosition,
                    isBusy: isBusy,
                    actionError: actionError,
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

  // The page itself: cover, title, info, status and the actions
  Widget _loaded(
    BuildContext context, {
    required BookEntity book,
    required bool isDownloaded,
    required bool hasReadingPosition,
    required bool isBusy,
    required String? actionError,
  }) => SliverMainAxisGroup(
    slivers: [
      // Cover
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p8,
        ),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: AppSize.w140,
              child: AspectRatio(
                aspectRatio: AppConstants.maktabaCoverAspectRatio,
                child: MaktabaCoverCard(
                  book: book,
                  onPressed: () => unawaited(_read(context, book)),
                ),
              ),
            ),
          ),
        ),
      ),

      // Title and author
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: AppTextStyles.font16W700Primary(context),
              ),
              if (book.author.isNotEmpty) ...[
                AppGap.h(AppSize.p4),
                Text(
                  book.author,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font14W500Secondary(context),
                ),
              ],
            ],
          ),
        ),
      ),

      // Info
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: SliverToBoxAdapter(
          child: AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (book.authorDeathYear > 0)
                  _infoRow(
                    context,
                    AppStrings.maktabaInfoDeath(book.authorDeathYear),
                  ),
                if (book.sizeKb > 0)
                  _infoRow(
                    context,
                    AppStrings.maktabaInfoSize(maktabaSizeLabel(book.sizeKb)),
                  ),
                _infoRow(
                  context,
                  AppStrings.maktabaInfoCategory(
                    maktabaCategoryTitle(book.categoryKey),
                  ),
                ),
                if (book.source.isNotEmpty)
                  _infoRow(context, AppStrings.maktabaInfoSource(book.source)),
                if (book.license.isNotEmpty)
                  _infoRow(
                    context,
                    AppStrings.maktabaInfoLicense(book.license),
                  ),
              ],
            ),
          ),
        ),
      ),

      // Saved state
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: SliverToBoxAdapter(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isDownloaded ? AppIcons.checkCircle : AppIcons.maktabaDownload,
                size: AppSize.icon20,
                color: isDownloaded
                    ? context.color.textBrand
                    : context.color.iconSecondary,
              ),
              AppGap.w(AppSize.p8),
              Flexible(
                child: Text(
                  isDownloaded
                      ? AppStrings.maktabaSavedOnDevice
                      : AppStrings.maktabaNotSaved,
                  style: isDownloaded
                      ? AppTextStyles.font12W700Brand(context)
                      : AppTextStyles.font12W500Secondary(context),
                ),
              ),
            ],
          ),
        ),
      ),

      // Failure of the last download/delete
      if (actionError != null)
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              actionError,
              textAlign: TextAlign.center,
              style: AppTextStyles.font12W500Error(context),
            ),
          ),
        ),

      // Actions
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              AppPrimaryButton(
                label: hasReadingPosition
                    ? AppStrings.maktabaContinueReading
                    : AppStrings.maktabaRead,
                expand: true,
                onPressed: isBusy
                    ? null
                    : () => unawaited(_read(context, book)),
              ),
              AppGap.h(AppSize.p12),
              if (isBusy)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: AppSize.icon20,
                      height: AppSize.icon20,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSize.progressStrokeWidth,
                      ),
                    ),
                    AppGap.w(AppSize.p8),
                    Text(
                      AppStrings.maktabaDownloading,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                  ],
                )
              else if (isDownloaded)
                AppSecondaryButton(
                  label: AppStrings.maktabaDeleteDownload,
                  expand: true,
                  onPressed: () => unawaited(_deleteDownload(context, book)),
                )
              else
                AppSecondaryButton(
                  label: AppStrings.maktabaDownload,
                  expand: true,
                  onPressed: () => unawaited(_download(context, book)),
                ),
              AppGap.h(AppSize.sbp),
            ],
          ),
        ),
      ),
    ],
  );

  // One info line
  Widget _infoRow(BuildContext context, String text) => Padding(
    padding: EdgeInsets.symmetric(vertical: AppSize.p4),
    child: Text(text, style: AppTextStyles.font14W500Primary(context)),
  );
}
