import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_cover.dart';

/// The one book row every surface uses: the cover on the right carrying the
/// title, then the title, author and death year. A started book shows «أكمل»
/// and its progress bar under the author line; an unstarted one shows the
/// chevron alone.
class MaktabaBookRow extends StatelessWidget {
  const MaktabaBookRow({
    required this.book,
    required this.onPressed,
    required this.onCoverPressed,
    super.key,
    this.progress,
    this.onLongPress,
  });

  final BookEntity book;

  /// Opens the reader, resuming the saved position when there is one.
  final VoidCallback onPressed;

  /// Opens the details sheet.
  final VoidCallback onCoverPressed;

  /// Share of the book already read; null for a book that was never started.
  final double? progress;

  final VoidCallback? onLongPress;

  bool get _isStarted => progress != null;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    onLongPress: onLongPress,
    semanticLabel: AppStrings.maktabaOpenBook(book.title),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: AppSize.p8),
      child: Row(
        children: [
          // Cover on the right, opening the details
          SizedBox(
            width: AppSize.w52,
            height: AppSize.h75,
            child: MaktabaBookCover(book: book, onPressed: onCoverPressed),
          ),
          AppGap.w(AppSize.p12),

          // Title column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  book.title,
                  maxLines: AppConstants.maxTwoLines,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                AppGap.h(AppSize.p2),
                Text(
                  maktabaBookAuthorLine(book),
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
                if (_isStarted) ...[
                  AppGap.h(AppSize.p6),
                  MaktabaBookProgressBar(progress: progress!),
                ],
              ],
            ),
          ),
          AppGap.w(AppSize.p8),

          // «أكمل» for a started book, the chevron alone otherwise
          if (_isStarted)
            Text(
              AppStrings.maktabaContinue,
              style: AppTextStyles.font14W700Brand(context),
            )
          else
            Icon(
              AppIcons.arrowForward,
              size: AppSize.icon20,
              color: context.color.iconSecondary,
            ),
        ],
      ),
    ),
  );
}

/// Reading progress, filled from the right in the reading direction.
class MaktabaBookProgressBar extends StatelessWidget {
  const MaktabaBookProgressBar({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return Semantics(
      label: AppStrings.maktabaBookProgress(maktabaProgressPercent(value)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSize.r4),
        child: SizedBox(
          height: AppSize.h4,
          child: ColoredBox(
            color: context.color.trackColor,
            child: FractionallySizedBox(
              widthFactor: value,
              alignment: AlignmentDirectional.centerStart,
              child: ColoredBox(color: context.color.primary),
            ),
          ),
        ),
      ),
    );
  }
}
