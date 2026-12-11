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
import 'package:sana/core/utils/app_id_generator.dart';
import 'package:sana/core/utils/app_validators.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/data/constants/azkar_constants.dart';
import 'package:sana/features/azkar/domain/extensions/custom_category_id_extension.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_custom_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/utils/unsaved_changes_guard.dart';
import 'package:sana/features/azkar/presentation/views/zikr_form_view.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_dialog.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/custom_azkar_form_items_section.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/custom_azkar_form_name_section.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/edit_target_count_bottom_sheet.dart';

class CustomAzkarFormView extends StatefulWidget {
  const CustomAzkarFormView({
    super.key,
    this.initialCategory,
    this.initialCategoryId,
  });

  final CustomCategoryEntity? initialCategory;
  final String? initialCategoryId;

  @override
  State<CustomAzkarFormView> createState() => _CustomAzkarFormViewState();
}

class _CustomAzkarFormViewState extends State<CustomAzkarFormView>
    with UnsavedChangesGuard<CustomAzkarFormView> {
  final _formKey = GlobalKey<FormState>();
  final _idGenerator = AppIdGenerator();
  final ValueNotifier<bool> _isSaving = ValueNotifier(false);
  late final Listenable _saveButtonListenable;
  late final TextEditingController _nameController;
  late List<ZikrEntity> _items;
  late List<ZikrEntity> _initialItems;
  late String _initialName;
  Set<String> _existingNames = const <String>{};
  CustomCategoryEntity? _loadedCategory;
  late bool _isLoadingInitial;
  String? _loadErrorMessage;

  // The directly passed category wins; the id-loaded one fills in otherwise.
  CustomCategoryEntity? get _effectiveCategory =>
      widget.initialCategory ?? _loadedCategory;

  bool get _isEditing => _effectiveCategory != null;
  bool get _isBuiltIn =>
      _effectiveCategory != null && !_effectiveCategory!.id.isCustomCategoryId;

  @override
  bool get isDirty =>
      _nameController.text.trim() != _initialName ||
      !_listEquals(_items, _initialItems);

  bool get canSave =>
      _validateName(_nameController.text) == null &&
      (_isBuiltIn || _items.isNotEmpty) &&
      (!_isEditing || isDirty) &&
      !_isSaving.value;

  String? _validateName(String? value) =>
      AppValidators.requiredField(value, AppStrings.azkarNameRequired) ??
      AppValidators.minLetters(
        value,
        AppConstants.minTextLength,
        AppStrings.tooShortText(AppConstants.minTextLength),
      ) ??
      AppValidators.duplicate(
        value,
        _existingNames,
        AppStrings.categoryNameDuplicate,
      );

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialCategory?.name ?? '',
    );
    _items = widget.initialCategory == null
        ? []
        : List.of(widget.initialCategory!.azkar);
    _initialItems = List.of(_items);
    _initialName = _nameController.text.trim();
    _saveButtonListenable = Listenable.merge([_nameController, _isSaving]);
    _isLoadingInitial =
        widget.initialCategory == null &&
        (widget.initialCategoryId?.isNotEmpty ?? false);
    if (_isLoadingInitial) {
      unawaited(_loadInitialCategory());
    } else {
      unawaited(_loadExistingNames());
    }
  }

  // Loads the category named by the route id (custom or built-in)
  Future<void> _loadInitialCategory() async {
    final categoryId = widget.initialCategoryId;
    if (categoryId == null || categoryId.isEmpty) return;

    CustomCategoryEntity? loaded;
    String? errorMessage;

    if (categoryId.isCustomCategoryId) {
      final result = await sl<GetCustomCategoriesUseCase>()();
      if (!mounted) return;
      switch (result) {
        case Success(data: final categories):
          loaded = categories
              .where((category) => category.id == categoryId)
              .firstOrNull;
        case FailureResult(:final failure):
          errorMessage = failure.message;
      }
    } else {
      final categoriesResult = await sl<GetAzkarCategoriesUseCase>()();
      if (!mounted) return;
      String? title;
      switch (categoriesResult) {
        case Success(data: final categories):
          title = categories
              .where((category) => category.key == categoryId)
              .firstOrNull
              ?.title;
        case FailureResult(:final failure):
          errorMessage = failure.message;
      }
      if (title != null) {
        final zikrsResult = await sl<GetZikrsByCategoryUseCase>()(categoryId);
        if (!mounted) return;
        switch (zikrsResult) {
          case Success(data: final azkar):
            loaded = CustomCategoryEntity(
              id: categoryId,
              name: title,
              azkar: azkar,
            );
          case FailureResult(:final failure):
            errorMessage = failure.message;
        }
      }
    }

    if (!mounted) return;
    if (loaded == null) {
      setState(() {
        _isLoadingInitial = false;
        _loadErrorMessage = errorMessage ?? AppStrings.pageNotFound;
      });
      return;
    }

    final category = loaded;
    setState(() {
      _loadedCategory = category;
      _isLoadingInitial = false;
      _loadErrorMessage = null;
      _nameController.text = category.name;
      _items = List.of(category.azkar);
      _initialItems = List.of(_items);
      _initialName = category.name.trim();
    });
    await _loadExistingNames();
  }

  // Retries loading the category named by the route id
  void _retryLoadInitialCategory() {
    setState(() {
      _isLoadingInitial = true;
      _loadErrorMessage = null;
    });
    unawaited(_loadInitialCategory());
  }

  Future<void> _loadExistingNames() async {
    final custom = await sl<GetCustomCategoriesUseCase>()();
    final builtIn = await sl<GetAzkarCategoriesUseCase>()();
    if (!mounted) return;

    final names = <String>{};
    if (custom is Success<List<CustomCategoryEntity>>) {
      names.addAll(
        custom.data.map((item) => AppValidators.collapseWhitespace(item.name)),
      );
    }
    if (builtIn is Success<List<AzkarCategoryEntity>>) {
      names.addAll(
        builtIn.data.map(
          (item) => AppValidators.collapseWhitespace(item.title),
        ),
      );
    }
    names.remove(AppValidators.collapseWhitespace(_initialName));

    setState(() => _existingNames = names);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _isSaving.dispose();
    super.dispose();
  }

  bool _listEquals(List<ZikrEntity> first, List<ZikrEntity> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }

  Future<void> _openZikrForm([int? editIndex]) async {
    final existingItem = editIndex != null ? _items[editIndex] : null;

    await context.pushNamed<void>(
      AppRoutes.zikrFormView,
      extra: ZikrFormViewArgs(
        initialZikr: existingItem,
        generateNextId: () => _idGenerator.nextInt(
          existingIds: _items.map((item) => item.id).toSet(),
        ),
        onSave: (zikr) {
          if (!mounted) return;
          setState(() {
            if (editIndex != null) {
              _items[editIndex] = zikr;
            } else {
              _items.add(zikr);
            }
          });
        },
      ),
    );
  }

  void _editItem(int index) {
    final zikr = _items[index];
    final isBuiltInZikr = _isBuiltIn && !zikr.canBeDeleted;

    if (isBuiltInZikr) {
      unawaited(
        AppBottomSheet.show<int>(
          context: context,
          enableDrag: false,
          child: EditTargetCountBottomSheet(initialCount: zikr.count),
        ).then((newCount) {
          if (newCount != null && newCount != zikr.count && mounted) {
            setState(() {
              _items[index] = zikr.copyWith(count: newCount);
            });
          }
        }),
      );
      return;
    }

    unawaited(_openZikrForm(index));
  }

  Future<void> _deleteItem(int index) async {
    final zikr = _items[index];
    if (_isBuiltIn && !zikr.canBeDeleted) return;

    final confirmed = await CustomConfirmationDialog.show(
      context: context,
      title: AppStrings.deleteZikr,
      message: AppStrings.deleteItemDialogMessage,
      confirmText: AppStrings.delete,
      cancelText: AppStrings.cancel,
      isDestructive: true,
    );

    if (confirmed == true && mounted) {
      setState(() => _items.removeAt(index));
    }
  }

  void _reorderItems(int oldIndex, int newIndex) {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  Future<void> _saveCategory(CustomAzkarCubit cubit) async {
    if (_isSaving.value) return;

    if (_isEditing && !isDirty) {
      context.popOnce();
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final id =
        _effectiveCategory?.id ??
        _idGenerator.next(prefix: customCategoryIdPrefix);
    final name = _nameController.text.trim();

    final category = CustomCategoryEntity(
      id: id,
      name: name,
      azkar: List.of(_items),
      createdAt: _effectiveCategory?.createdAt ?? DateTime.now(),
    );

    _isSaving.value = true;
    final result = await cubit.saveCustomCategory(category);
    if (!mounted || !context.mounted) return;

    if (result is FailureResult<void>) {
      // Keep the form usable so the user can retry the save.
      _isSaving.value = false;
      final message = result.failure.message;
      AppToast.show(context, message, type: AppToastType.error);
      return;
    }

    AppToast.show(
      context,
      AppStrings.azkarSavedSuccess,
      type: AppToastType.success,
    );
    context.popOnce(category);
  }

  @override
  Widget build(BuildContext context) => BlocProvider<AzkarTasbeehSettingsCubit>(
    create: (context) {
      final cubit = sl<AzkarTasbeehSettingsCubit>();
      unawaited(cubit.loadSettings());
      return cubit;
    },
    child: BlocProvider<CustomAzkarCubit>(
      create: (context) => sl<CustomAzkarCubit>(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<CustomAzkarCubit>();

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              unawaited(closeWithGuard());
            },
            child: Scaffold(
              body: Form(
                key: _formKey,
                child: CustomScrollView(
                  slivers: [
                    // Header
                    CommonSliverAppBar(
                      title: _isEditing || _isLoadingInitial
                          ? AppStrings.editAzkar
                          : AppStrings.addCustomAzkar,
                      isPinned: true,
                      onBackPressed: () => unawaited(closeWithGuard()),
                      actions: [
                        AppIconButton(
                          icon: AppIcons.info,
                          tooltip: AppStrings.helpGuide,
                          onPressed: () => unawaited(
                            AzkarHelpDialog.show(
                              context,
                              scope: AzkarHelpScope.customAzkarForm,
                            ),
                          ),
                        ),
                        ListenableBuilder(
                          listenable: _saveButtonListenable,
                          builder: (context, _) => AppTextButton(
                            label: AppStrings.save,
                            onPressed: canSave
                                ? () => unawaited(_saveCategory(cubit))
                                : null,
                          ),
                        ),
                      ],
                    ),
                    // Body
                    _isLoadingInitial
                        ? SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text(
                                AppStrings.loading,
                                style: AppTextStyles.font14W500Secondary(
                                  context,
                                ),
                              ),
                            ),
                          )
                        : _loadErrorMessage != null
                        ? SliverLayoutBuilder(
                            builder: (context, constraints) =>
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: AppStateView.error(
                                    message: _loadErrorMessage!,
                                    onRetry: _retryLoadInitialCategory,
                                    // Subtract the bottom clearance (sbp +
                                    // gesture inset) so it never scrolls.
                                    fillHeight:
                                        constraints.remainingPaintExtent -
                                        (AppSize.sbp + context.bottomPadding),
                                  ),
                                ),
                          )
                        : SliverMainAxisGroup(
                            slivers: [
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: AppSize.shp.copyWith(
                                    top: AppSize.stp,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            fit: FlexFit.loose,
                                            child: AppTextButton(
                                              icon: AppIcons.addCircle,
                                              label: AppStrings.addZikr,
                                              onPressed: () =>
                                                  unawaited(_openZikrForm()),
                                            ),
                                          ),
                                          AppGap.w(AppSize.p8),
                                          Expanded(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Icon(
                                                  AppIcons.info,
                                                  size: AppSize.icon16,
                                                  color: context
                                                      .color
                                                      .iconSecondary,
                                                ),
                                                AppGap.w(AppSize.p4),
                                                Flexible(
                                                  child: Text(
                                                    AppStrings.reorderZikrHint,
                                                    textAlign: TextAlign.start,
                                                    style:
                                                        AppTextStyles.font12W500Secondary(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      AppGap.h(AppSize.p8),
                                      const AppDivider(),
                                      AppGap.h(AppSize.p16),
                                    ],
                                  ),
                                ),
                              ),
                              CustomAzkarFormNameSection(
                                controller: _nameController,
                                isLocked: _isBuiltIn,
                                validator: _validateName,
                              ),
                              CustomAzkarFormItemsSection(
                                items: _items,
                                isBuiltIn: _isBuiltIn,
                                topInset: context.appBarInset,
                                onEdit: _editItem,
                                onDelete: (index) =>
                                    unawaited(_deleteItem(index)),
                                onReorder: _reorderItems,
                              ),
                              // Bottom clearance: sbp + keyboard + gesture inset.
                              SliverPadding(
                                padding: EdgeInsetsDirectional.only(
                                  bottom:
                                      AppSize.sbp +
                                      context.keyboardHeight +
                                      context.bottomPadding,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
