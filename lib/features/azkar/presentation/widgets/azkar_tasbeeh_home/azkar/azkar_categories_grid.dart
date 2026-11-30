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
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/enums/azkar_category_type.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/utils/azkar_destructive_action.dart';
import 'package:sana/features/azkar/presentation/utils/azkar_settings_flow.dart';
import 'package:sana/features/azkar/presentation/utils/open_custom_azkar_form.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_category_card.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_category_actions_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_reminder_form_sheet.dart';

class AzkarCategoriesGrid extends StatelessWidget {
  const AzkarCategoriesGrid({
    required this.categories,
    super.key,
  });

  final List<AzkarCategoryEntity> categories;

  @override
  Widget build(BuildContext context) => AppSliverGrid.extent(
    maxCrossAxisExtent: AppSize.categoryTileMaxExtent,
    mainAxisExtent: AppSize.azkarCategoryTileHeight,
    mainAxisSpacing: AppSize.p8,
    crossAxisSpacing: AppSize.p4,
    childAspectRatio: AppConstants.azkarCategoryTileAspectRatio,
    itemCount: categories.length,
    padding: AppSize.shp,

    itemBuilder: (context, index) {
      final category = categories[index];
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppSize.categoryTileMaxExtent,
          ),
          child: AzkarCategoryCard(
            type: category.isCustom
                ? null
                : AzkarCategoryType.fromKey(category.key),
            title: category.cardTitle,
            onTap: () async {
              await context.pushNamed(
                AppRoutes.zikrListView,
                pathParameters: {AppRoutes.categoryParam: category.key},
                extra: category.title,
              );
              if (context.mounted) {
                unawaited(
                  context.read<AzkarCategoriesCubit>().loadCategories(),
                );
              }
            },
            onLongPress: () => unawaited(_openActions(context, category)),
          ),
        ),
      );
    },
  );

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
        categoryName: category.title,
      ),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case AzkarCategoryAction.fontSize:
        await AzkarSettingsFlow.openWithGoBack(
          context,
          reopenOptions: () => _openActions(context, category),
        );
      case AzkarCategoryAction.edit:
        await _editCategory(context, category);
      case AzkarCategoryAction.restore:
        await _restoreCategory(context, category);
      case AzkarCategoryAction.delete:
        await _deleteCategory(context, category);
      case AzkarCategoryAction.reminder:
        await _openReminders(context, category);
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
        child: AzkarReminderFormSheet(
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
  );

  Future<void> _removeCategory(
    BuildContext context,
    AzkarCategoryEntity category, {
    required String title,
    required String message,
    required String confirmText,
    required String? successMessage,
  }) async {
    final succeeded = await AzkarDestructiveAction.run(
      context,
      title: title,
      message: message,
      confirmText: confirmText,
      successMessage: successMessage,
      action: () =>
          context.read<CustomAzkarCubit>().deleteCustomCategory(category.key),
    );
    if (succeeded && context.mounted) {
      unawaited(context.read<AzkarCategoriesCubit>().loadCategories());
    }
  }
}
