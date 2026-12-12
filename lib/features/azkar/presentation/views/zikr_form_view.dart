import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_route_args.dart';
import 'package:sana/core/utils/app_validators.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/inputs/app_text_area_field.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/features/azkar/data/constants/azkar_constants.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/utils/unsaved_changes_guard.dart';

class ZikrFormViewArgs extends AppRouteArgs {
  const ZikrFormViewArgs({
    required this.generateNextId,
    required this.onSave,
    this.initialZikr,
  });

  final ZikrEntity? initialZikr;
  final int Function() generateNextId;
  final ValueChanged<ZikrEntity> onSave;
}

class ZikrFormView extends StatefulWidget {
  const ZikrFormView({required this.args, super.key});

  final ZikrFormViewArgs args;

  @override
  State<ZikrFormView> createState() => _ZikrFormViewState();
}

class _ZikrFormViewState extends State<ZikrFormView>
    with UnsavedChangesGuard<ZikrFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _countController;
  late final String _initialText;
  late final String _initialDescription;
  late final String _initialCount;
  bool _submitted = false;
  bool _canSave = false;

  bool get _isValid {
    final count = AppValidators.parseCount(_countController.text);
    final description = _descriptionController.text.trim();
    final shortText = AppStrings.tooShortText(AppConstants.minTextLength);
    return AppValidators.requiredField(
              _textController.text,
              AppStrings.zikrTextRequired,
            ) ==
            null &&
        AppValidators.arabicLetters(
              _textController.text,
              AppStrings.arabicLettersRequired,
            ) ==
            null &&
        AppValidators.minLetters(
              _textController.text,
              AppConstants.minTextLength,
              shortText,
            ) ==
            null &&
        (description.isEmpty ||
            AppValidators.minLetters(
                  description,
                  AppConstants.minTextLength,
                  shortText,
                ) ==
                null) &&
        count != null &&
        count > 0 &&
        count <= tasbeehMaxCount;
  }

  @override
  bool get isDirty =>
      _textController.text.trim() != _initialText ||
      _descriptionController.text.trim() != _initialDescription ||
      _countController.text.trim() != _initialCount;

  @override
  void initState() {
    super.initState();
    final initialZikr = widget.args.initialZikr;
    _textController = TextEditingController(text: initialZikr?.text ?? '');
    _descriptionController = TextEditingController(
      text: initialZikr?.description ?? '',
    );
    _countController = TextEditingController(
      text: initialZikr?.count.toString() ?? '',
    );
    _initialText = _textController.text.trim();
    _initialDescription = _descriptionController.text.trim();
    _initialCount = _countController.text.trim();
    _canSave = _isValid;
    _textController.addListener(_updateCanSave);
    _descriptionController.addListener(_updateCanSave);
    _countController.addListener(_updateCanSave);
  }

  @override
  void dispose() {
    _textController.dispose();
    _descriptionController.dispose();
    _countController.dispose();
    super.dispose();
  }

  void _updateCanSave() {
    final canSave = _isValid;
    if (canSave == _canSave) return;
    setState(() => _canSave = canSave);
  }

  void _submit() {
    final form = _formKey.currentState;
    if (_submitted || form == null || !form.validate()) return;

    final count = AppValidators.parseCount(_countController.text.trim());
    if (count == null || count <= 0) return;

    final description = AppValidators.collapseWhitespace(
      _descriptionController.text,
    );
    final zikr = ZikrEntity(
      id: widget.args.initialZikr?.id ?? widget.args.generateNextId(),
      text: AppValidators.collapseWhitespace(_textController.text),
      count: count,
      description: description.isEmpty ? null : description,
      isUserAdded: widget.args.initialZikr?.isUserAdded ?? true,
    );

    _submitted = true;
    widget.args.onSave(zikr);
    context.popOnce();
  }

  @override
  Widget build(BuildContext context) => PopScope(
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
              title: widget.args.initialZikr == null
                  ? AppStrings.addZikr
                  : AppStrings.editZikr,
              isPinned: true,
              onBackPressed: () => unawaited(closeWithGuard()),
              actions: [
                AppTextButton(
                  label: AppStrings.save,
                  onPressed: _canSave && !_submitted ? _submit : null,
                ),
              ],
            ),
            // Body
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSize.shp.copyWith(top: AppSize.stp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextAreaField(
                      controller: _textController,
                      label: AppStrings.zikrText,
                      hint: AppStrings.zikrTextHint,
                      maxLength: zikrTextMaxLength,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      minHeight: AppSize.h75,
                      isRequired: true,
                      inputFormatters: AppValidators.arabicInputFormatters,
                      validator: (value) =>
                          AppValidators.requiredField(
                            value,
                            AppStrings.zikrTextRequired,
                          ) ??
                          AppValidators.arabicLetters(
                            value,
                            AppStrings.arabicLettersRequired,
                          ) ??
                          AppValidators.minLetters(
                            value,
                            AppConstants.minTextLength,
                            AppStrings.tooShortText(
                              AppConstants.minTextLength,
                            ),
                          ),
                    ),
                    AppGap.h(AppSize.p16),
                    AppTextAreaField(
                      controller: _descriptionController,
                      label: AppStrings.zikrVirtue,
                      hint: AppStrings.zikrVirtueHint,
                      maxLength: zikrVirtueMaxLength,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      minHeight: AppSize.h56,
                      isOptional: true,
                      inputFormatters: AppValidators.arabicInputFormatters,
                      validator: (value) => AppValidators.minLetters(
                        value,
                        AppConstants.minTextLength,
                        AppStrings.tooShortText(AppConstants.minTextLength),
                      ),
                    ),
                    AppGap.h(AppSize.p16),
                    AppTextField(
                      controller: _countController,
                      label: AppStrings.targetCount,
                      hint: AppStrings.targetCountHint,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: AppValidators.digitsOnlyInputFormatters(
                        tasbeehTargetCountMaxDigits,
                      ),
                      validator: (value) => AppValidators.targetCount(
                        value,
                        emptyError: AppStrings.targetCountRequired,
                        greaterThanZeroError:
                            AppStrings.targetCountGreaterThanZero,
                        max: tasbeehMaxCount,
                        maxError: AppStrings.tasbeehTargetMaxError(
                          tasbeehMaxCount,
                        ),
                      ),
                    ),
                    AppGap.h(AppSize.p16),
                  ],
                ),
              ),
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
      ),
    ),
  );
}
