import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/inputs/field_label.dart';
import 'package:sana/core/constants/app_durations.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.hintText,
    this.controller,
    this.focusNode,
    this.obscureText = false,
    this.autofocus = false,
    this.onChanged,
    this.validator,
    this.inputFormatters,
    this.keyboardType,
    this.leading,
    this.trailing,
    this.isDisabled = false,
    this.readOnly = false,
    this.isLocked = false,
    this.onTap,
    this.hasError = false,
    this.highlightOnFocus = true,
    this.maxLines = AppConstants.maxOneLine,
    this.isRequired = false,
    this.isOptional = false,
    this.maxLength,
    this.minHeight,
    this.canExpand = false,
    this.showCharacterCount = false,
  });

  final String? label;
  final String? hint;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final Widget? leading;
  final Widget? trailing;
  final bool isDisabled;
  final bool readOnly;
  final bool isLocked;
  final VoidCallback? onTap;
  final bool hasError;
  final bool highlightOnFocus;
  final int? maxLines;
  final bool isRequired;
  final bool isOptional;
  final int? maxLength;
  final double? minHeight;
  final bool canExpand;
  final bool showCharacterCount;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _internalFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (oldWidget.focusNode == null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      if (widget.focusNode == null) _internalFocusNode ??= FocusNode();
    }
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = widget.isDisabled
        ? context.color.surfaceDisabled
        : context.color.secondaryScaffoldBackgroundColor;

    final textStyle = widget.isDisabled
        ? AppTextStyles.font14W500Secondary(context)
        : AppTextStyles.font14W500Primary(context);

    final hintStyle = AppTextStyles.font14W500Secondary(context);
    final errorStyle = AppTextStyles.font12W500Error(context);
    final effectiveHint = widget.hint ?? widget.hintText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          FieldLabel(
            label: widget.label!,
            isRequired: widget.isRequired,
            isOptional: widget.isOptional,
          ),
          AppGap.h(AppSize.p12),
        ],
        FormField<String>(
          initialValue: widget.controller?.text,
          validator: (value) {
            final current = widget.controller?.text ?? value;
            return widget.validator?.call(current);
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListenableBuilder(
                listenable: _focusNode,
                builder: (context, _) {
                  final borderColor = widget.hasError || field.hasError
                      ? AppColorsCommon.errorColor
                      : _focusNode.hasFocus && widget.highlightOnFocus
                      ? context.color.borderBrand
                      : context.color.dividerColor;

                  // The border sits between the container edge and the field,
                  // so the field itself keeps 48 px inside it.
                  final singleLineHeight = math.max(
                    AppSize.h48,
                    AppConstants.minTapTarget +
                        AppSize.borderWidth * AppConstants.boxBorderSides,
                  );
                  final requestedHeight =
                      widget.minHeight ??
                      (widget.canExpand
                          ? AppSize.h75
                          : (widget.maxLines == AppConstants.maxOneLine
                                ? singleLineHeight
                                : null));
                  // Even an explicit minHeight never drops the tap target
                  // below the Android guideline.
                  final fieldHeight = requestedHeight == null
                      ? null
                      : math.max(
                          requestedHeight,
                          AppConstants.minTapTarget +
                              AppSize.borderWidth * AppConstants.boxBorderSides,
                        );

                  return Container(
                    height: fieldHeight,
                    constraints: widget.minHeight != null
                        ? BoxConstraints(minHeight: widget.minHeight!)
                        : (widget.canExpand
                              ? BoxConstraints(minHeight: AppSize.h75)
                              : null),
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(AppSize.r12),
                      border: Border.all(
                        color: borderColor,
                        width: AppSize.borderWidth,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: widget.canExpand
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        if (widget.leading != null) ...[
                          widget.leading!,
                          AppGap.w(AppSize.p8),
                        ],
                        Expanded(
                          child: Actions(
                            actions: {
                              ExtendSelectionVerticallyToAdjacentPageIntent:
                                  CallbackAction<
                                    ExtendSelectionVerticallyToAdjacentPageIntent
                                  >(
                                    onInvoke: (intent) {
                                      final controller = widget.controller;
                                      if (controller != null) {
                                        final text = controller.text;
                                        final newOffset = intent.forward
                                            ? text.length
                                            : 0;
                                        controller.selection =
                                            TextSelection.collapsed(
                                              offset: newOffset,
                                            );
                                      }
                                      return null;
                                    },
                                  ),
                            },
                            child: Focus(
                              canRequestFocus: !widget.isLocked,
                              onKeyEvent: (node, event) {
                                if (event is KeyDownEvent &&
                                    (event.logicalKey ==
                                            LogicalKeyboardKey.pageDown ||
                                        event.logicalKey ==
                                            LogicalKeyboardKey.pageUp)) {
                                  final controller = widget.controller;
                                  if (controller != null) {
                                    final text = controller.text;
                                    final newOffset =
                                        event.logicalKey ==
                                            LogicalKeyboardKey.pageDown
                                        ? text.length
                                        : 0;
                                    controller.selection =
                                        TextSelection.collapsed(
                                          offset: newOffset,
                                        );
                                  }
                                  return KeyEventResult.handled;
                                }
                                return KeyEventResult.ignored;
                              },
                              // The field must itself be at least a 48 px tap
                              // target; the surrounding container is not the
                              // semantics node that accessibility checks.
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: AppConstants.minTapTarget,
                                ),
                                child: TextField(
                                  controller: widget.controller,
                                  focusNode: _focusNode,
                                  obscureText: widget.obscureText,
                                  autofocus: widget.autofocus,
                                  maxLines: widget.maxLines,
                                  expands: widget.canExpand,
                                  maxLength: widget.maxLength,
                                  maxLengthEnforcement: widget.maxLength != null
                                      ? MaxLengthEnforcement.enforced
                                      : MaxLengthEnforcement.none,
                                  buildCounter:
                                      (
                                        context, {
                                        required currentLength,
                                        required isFocused,
                                        required maxLength,
                                      }) => null,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.start,
                                  // Keeps the focused field visible above the
                                  // keyboard inside a bottom sheet's scroll view.
                                  scrollPadding: EdgeInsets.only(
                                    bottom:
                                        AppSize.keyboardHeight(context) +
                                        AppSize.p24,
                                  ),
                                  onChanged: (value) {
                                    field.didChange(value);
                                    widget.onChanged?.call(value);
                                  },
                                  inputFormatters: widget.inputFormatters,
                                  keyboardType: widget.keyboardType,
                                  enabled: !widget.isDisabled,
                                  readOnly: widget.readOnly || widget.isLocked,
                                  canRequestFocus: !widget.isLocked,
                                  onTap: widget.onTap,
                                  style: textStyle,
                                  decoration: InputDecoration(
                                    hintText: effectiveHint,
                                    hintStyle: hintStyle,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: widget.leading == null
                                          ? (widget.canExpand
                                                ? AppSize.p12
                                                : AppSize.p16)
                                          : 0,
                                      vertical: AppSize.p12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (widget.trailing != null) ...[
                          AppGap.w(AppSize.p8),
                          widget.trailing!,
                          AppGap.w(AppSize.p12),
                        ],
                      ],
                    ),
                  );
                },
              ),
              if (field.hasError &&
                  !(widget.showCharacterCount &&
                      widget.maxLength != null &&
                      widget.controller != null)) ...[
                AppGap.h(AppSize.p4),
                _FieldErrorText(
                  errorText: field.errorText!,
                  style: errorStyle,
                ),
              ],
              if (widget.showCharacterCount &&
                  widget.maxLength != null &&
                  widget.controller != null) ...[
                AppGap.h(AppSize.p8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: field.hasError
                          ? _FieldErrorText(
                              errorText: field.errorText!,
                              style: errorStyle,
                            )
                          : const SizedBox.shrink(),
                    ),
                    AppGap.w(AppSize.p8),
                    Flexible(
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: widget.controller!,
                        builder: (context, value, _) => Text(
                          AppStrings.charCounter(
                            value.text.characters.length,
                            widget.maxLength!,
                          ),
                          maxLines: AppConstants.maxOneLine,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.font12W500Secondary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldErrorText extends StatelessWidget {
  const _FieldErrorText({required this.errorText, required this.style});

  final String errorText;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (context.shouldReduceMotion) return Text(errorText, style: style);
    return Text(errorText, style: style)
        .animate(key: ValueKey(errorText))
        .fadeIn(
          duration: AppDurations.ms200,
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.2,
          end: AppConstants.progressStart,
          duration: AppDurations.ms200,
          curve: Curves.easeOut,
        );
  }
}
