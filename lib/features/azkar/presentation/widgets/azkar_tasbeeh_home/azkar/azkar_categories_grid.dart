import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/enums/azkar_category_type.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/extensions/azkar_category_type_icon.dart';
import 'package:sana/features/azkar/presentation/utils/azkar_destructive_action.dart';

import 'package:sana/features/azkar/presentation/utils/open_custom_azkar_form.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_dialog.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_category_actions_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_reminder_form_bottom_sheet.dart';
import 'package:sana/core/constants/app_durations.dart';

class AzkarCategoriesGrid extends StatelessWidget {
  const AzkarCategoriesGrid({
    required this.categories,
    super.key,
    this.scrollable = false,
  });

  final List<AzkarCategoryEntity> categories;
  final bool scrollable;

  static double _labelBoxHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(AppSize.f12) *
      AppConstants.azkarCategoryLabelLineHeight *
      AppConstants.maxTwoLines;

  static double _cellHeight(BuildContext context) =>
      AppSize.p6 * AppConstants.boxBorderSides +
      AppSize.icon24 +
      AppSize.p4 +
      _labelBoxHeight(context);

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: AppConstants.progressStart,
        end: AppConstants.progressComplete,
      ),
      duration: context.shouldReduceMotion ? Duration.zero : AppDurations.ms200,
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: child,
      ),
      child: AppActionToolbarContainer(
        child: scrollable
            ? SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _rows(context),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: _rows(context),
              ),
      ),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final rows = <Widget>[];
    const columnCount = AppConstants.azkarCategoriesColumnCount;
    for (var start = 0; start < categories.length; start += columnCount) {
      final rowCategories = categories
          .skip(start)
          .take(columnCount)
          .toList(growable: false);
      final cells = <Widget>[];
      for (var index = 0; index < columnCount; index++) {
        if (index > 0) {
          cells.add(
            index < rowCategories.length
                ? const AppActionToolbarDivider(direction: Axis.horizontal)
                : SizedBox(
                    width:
                        AppSize.dividerThickness +
                        AppSize.p4 * AppConstants.boxBorderSides,
                  ),
          );
        }
        if (index < rowCategories.length) {
          final category = rowCategories[index];
          cells.add(
            Expanded(
              child: _AzkarCategoryCell(
                category: category,
                onTap: () => unawaited(_openCategory(context, category)),
                onLongPress: () => unawaited(_openActions(context, category)),
              ),
            ),
          );
        } else {
          cells.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (start > 0) {
        rows.add(const AppActionToolbarDivider(direction: Axis.vertical));
      }
      rows.add(
        SizedBox(
          height: _cellHeight(context),
          child: Row(children: cells),
        ),
      );
    }
    return rows;
  }

  Future<void> _openCategory(
    BuildContext context,
    AzkarCategoryEntity category,
  ) async {
    await context.pushNamed(
      AppRoutes.zikrListView,
      pathParameters: {AppRoutes.categoryParam: category.key},
      extra: category.title,
    );
    if (context.mounted) {
      unawaited(context.read<AzkarCategoriesCubit>().loadCategories());
    }
  }

  Future<void> _openActions(
    BuildContext context,
    AzkarCategoryEntity category,
  ) async {
    final canOpenReminder = (sl<AzkarRemindersCubit>()..load())
        .canOpenReminderFor(category.key);
    final action = await AppBottomSheet.show<AzkarCategoryAction>(
      context: context,
      child: AzkarCategoryActionsBottomSheet(
        isCustom: category.isCustom,
        canRestore: category.isModified,
        canOpenReminder: canOpenReminder,
        categoryId: category.key,
      ),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case AzkarCategoryAction.edit:
        await _editCategory(context, category);
      case AzkarCategoryAction.restore:
        await _restoreCategory(context, category);
      case AzkarCategoryAction.delete:
        await _deleteCategory(context, category);
      case AzkarCategoryAction.reminder:
        await _openReminders(context, category);
      case AzkarCategoryAction.guidance:
        await AzkarHelpDialog.show(
          context,
          scope: AzkarHelpScope.azkarReading,
        );
    }
  }

  Future<void> _openReminders(
    BuildContext context,
    AzkarCategoryEntity category,
  ) async {
    final goBack = await AppBottomSheet.show<bool>(
      context: context,
      child: BlocProvider<AzkarRemindersCubit>.value(
        value: sl<AzkarRemindersCubit>(),
        child: AzkarReminderFormBottomSheet(
          categoryId: category.key,
          categoryName: category.title,
          showBackButton: true,
        ),
      ),
    );
    if (goBack != true || !context.mounted) return;
    await _openActions(context, category);
  }

  Future<void> _editCategory(
    BuildContext context,
    AzkarCategoryEntity category,
  ) async {
    final result = await context
        .read<AzkarCategoriesCubit>()
        .getAzkarForCategory(category.key);
    if (!context.mounted) return;

    switch (result) {
      case Success(data: final azkar):
        await OpenCustomAzkarForm.andReload(
          context,
          category: CustomCategoryEntity(
            id: category.key,
            name: category.title,
            azkar: azkar,
          ),
          reload: () async {
            await context.read<AzkarCategoriesCubit>().loadCategories();
          },
        );
      case FailureResult(:final failure):
        AppToast.show(context, failure.message, type: AppToastType.error);
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    AzkarCategoryEntity category,
  ) => _removeCategory(
    context,
    category,
    title: AppStrings.deleteCustomAzkarDialogTitle,
    message: AppStrings.deleteCustomAzkarDialogMessage,
    confirmText: AppStrings.delete,
    successMessage: AppStrings.customAzkarDeletedSuccess,
  );

  Future<void> _restoreCategory(
    BuildContext context,
    AzkarCategoryEntity category,
  ) => _removeCategory(
    context,
    category,
    title: AppStrings.restoreCategoryDialogTitle,
    message: AppStrings.restoreCategoryDialogMessage,
    confirmText: AppStrings.restoreOriginal,
    successMessage: null,
    isRestore: true,
  );

  Future<void> _removeCategory(
    BuildContext context,
    AzkarCategoryEntity category, {
    required String title,
    required String message,
    required String confirmText,
    required String? successMessage,
    bool isRestore = false,
  }) async {
    final cubit = context.read<CustomAzkarCubit>();
    final succeeded = await AzkarDestructiveAction.run(
      context,
      title: title,
      message: message,
      confirmText: confirmText,
      successMessage: successMessage,
      action: () => isRestore
          ? cubit.restoreCustomCategory(category.key)
          : cubit.deleteCustomCategory(category.key),
    );
    if (succeeded && context.mounted) {
      unawaited(context.read<AzkarCategoriesCubit>().loadCategories());
    }
  }
}

class _AzkarCategoryCell extends StatelessWidget {
  const _AzkarCategoryCell({
    required this.category,
    required this.onTap,
    required this.onLongPress,
  });

  final AzkarCategoryEntity category;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onTap,
    onLongPress: onLongPress,
    semanticLabel: category.title,
    excludeChildSemantics: true,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p4,
        vertical: AppSize.p6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppSize.icon24,
            child: Icon(
              _icon,
              size: AppSize.icon24,
              color: context.color.iconPrimary,
            ),
          ),
          AppGap.h(AppSize.p4),
          SizedBox(
            height: AzkarCategoriesGrid._labelBoxHeight(context),
            child: Text(
              category.cardTitle,
              maxLines: AppConstants.maxTwoLines,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W700PrimaryCategory(context),
            ),
          ),
        ],
      ),
    ),
  );

  IconData get _icon => category.isCustom
      ? AppIcons.azkar
      : AzkarCategoryType.fromKey(category.key)?.icon ?? AppIcons.azkar;
}
