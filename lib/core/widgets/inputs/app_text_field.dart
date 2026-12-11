import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.obscureText = false,
    this.autofocus = false,
    this.onChanged,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.inputFormatters,
    this.keyboardType,
    this.leading,
    this.trailing,
    this.isDisabled = false,
    this.readOnly = false,
    this.isLocked = false,
    this.onTap,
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
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final Widget? leading;
  final Widget? trailing;
  final bool isDisabled;
  final bool readOnly;
  final bool isLocked;
  final VoidCallback? onTap;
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

  // Non-null whenever no external node is given: created in initState and
  // recreated in didUpdateWidget when the external node is removed.
  FocusNode get _focusNode {
    final external = widget.focusNode;
    if (external != null) return external;
    return _internalFocusNode!;
  }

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
    final showsCounter =
        widget.showCharacterCount &&
        widget.maxLength != null &&
        widget.controller != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          _FieldLabel(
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
          autovalidateMode: widget.autovalidateMode,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FocusedFieldShell(
                focusNode: _focusNode,
                hasError: field.hasError,
                fillColor: fillColor,
                minHeight: widget.minHeight,
                canExpand: widget.canExpand,
                maxLines: widget.maxLines,
                leading: widget.leading,
                trailing: widget.trailing,
                controller: widget.controller,
                isLocked: widget.isLocked,
                obscureText: widget.obscureText,
                autofocus: widget.autofocus,
                maxLength: widget.maxLength,
                enabled: !widget.isDisabled,
                readOnly: widget.readOnly || widget.isLocked,
                onTap: widget.onTap,
                textStyle: textStyle,
                hintText: widget.hint,
                hintStyle: hintStyle,
                inputFormatters: widget.inputFormatters,
                keyboardType: widget.keyboardType,
                onChanged: (value) {
                  field.didChange(value);
                  widget.onChanged?.call(value);
                },
              ),
              if (field.hasError && !showsCounter) ...[
                AppGap.h(AppSize.p4),
                _FieldErrorText(
                  errorText: field.errorText!,
                  style: errorStyle,
                ),
              ],
              if (showsCounter) ...[
                AppGap.h(AppSize.p8),
                _CounterRow(
                  errorText: field.hasError ? field.errorText : null,
                  errorStyle: errorStyle,
                  controller: widget.controller!,
                  maxLength: widget.maxLength!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Rebuilds only the bordered shell (border colour + height) when focus or
// error state changes, instead of rebuilding the whole field.
class _FocusedFieldShell extends StatelessWidget {
  const _FocusedFieldShell({
    required this.focusNode,
    required this.hasError,
    required this.fillColor,
    required this.minHeight,
    required this.canExpand,
    required this.maxLines,
    required this.leading,
    required this.trailing,
    required this.controller,
    required this.isLocked,
    required this.obscureText,
    required this.autofocus,
    required this.maxLength,
    required this.enabled,
    required this.readOnly,
    required this.onTap,
    required this.textStyle,
    required this.hintText,
    required this.hintStyle,
    required this.inputFormatters,
    required this.keyboardType,
    required this.onChanged,
  });

  final FocusNode focusNode;
  final bool hasError;
  final Color fillColor;
  final double? minHeight;
  final bool canExpand;
  final int? maxLines;
  final Widget? leading;
  final Widget? trailing;
  final TextEditingController? controller;
  final bool isLocked;
  final bool obscureText;
  final bool autofocus;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextStyle textStyle;
  final String? hintText;
  final TextStyle hintStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: focusNode,
    builder: (context, _) {
      final borderColor = hasError
          ? AppColorsCommon.errorColor
          : focusNode.hasFocus
          ? context.color.borderBrand
          : context.color.dividerColor;

      // The border sits between the container edge and the field, so the
      // field itself keeps 48 px inside it. Height is the single
      // constraint source on the box, clamped so even an explicit
      // minHeight never drops below the tap target.
      final tapTargetHeight =
          AppConstants.minTapTarget +
          AppSize.borderWidth * AppConstants.boxBorderSides;
      final singleLineHeight = math.max(AppSize.h48, tapTargetHeight);
      final requestedHeight =
          minHeight ??
          (canExpand
              ? AppSize.h75
              : (maxLines == AppConstants.maxOneLine
                    ? singleLineHeight
                    : null));
      final fieldHeight = requestedHeight == null
          ? null
          : math.max(requestedHeight, tapTargetHeight);

      return _BorderedFieldShell(
        borderColor: borderColor,
        fillColor: fillColor,
        height: fieldHeight,
        canExpand: canExpand,
        leading: leading,
        trailing: trailing,
        child: _CaretField(
          controller: controller,
          focusNode: focusNode,
          hasLeading: leading != null,
          isLocked: isLocked,
          obscureText: obscureText,
          autofocus: autofocus,
          maxLines: maxLines,
          canExpand: canExpand,
          maxLength: maxLength,
          enabled: enabled,
          readOnly: readOnly,
          onTap: onTap,
          textStyle: textStyle,
          hintText: hintText,
          hintStyle: hintStyle,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          onChanged: onChanged,
        ),
      );
    },
  );
}

class _BorderedFieldShell extends StatelessWidget {
  const _BorderedFieldShell({
    required this.borderColor,
    required this.fillColor,
    required this.height,
    required this.canExpand,
    required this.leading,
    required this.trailing,
    required this.child,
  });

  final Color borderColor;
  final Color fillColor;
  final double? height;
  final bool canExpand;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final leadingWidget = leading;
    final trailingWidget = trailing;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppSize.r12),
        border: Border.all(color: borderColor, width: AppSize.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: canExpand
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (leadingWidget != null) ...[
            leadingWidget,
            AppGap.w(AppSize.p8),
          ],
          Expanded(child: child),
          if (trailingWidget != null) ...[
            AppGap.w(AppSize.p8),
            trailingWidget,
            AppGap.w(AppSize.p12),
          ],
        ],
      ),
    );
  }
}

class _CaretField extends StatelessWidget {
  const _CaretField({
    required this.controller,
    required this.focusNode,
    required this.hasLeading,
    required this.isLocked,
    required this.obscureText,
    required this.autofocus,
    required this.maxLines,
    required this.canExpand,
    required this.maxLength,
    required this.enabled,
    required this.readOnly,
    required this.onTap,
    required this.textStyle,
    required this.hintText,
    required this.hintStyle,
    required this.inputFormatters,
    required this.keyboardType,
    required this.onChanged,
  });

  final TextEditingController? controller;
  final FocusNode focusNode;
  final bool hasLeading;
  final bool isLocked;
  final bool obscureText;
  final bool autofocus;
  final int? maxLines;
  final bool canExpand;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextStyle textStyle;
  final String? hintText;
  final TextStyle hintStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;

  // PageUp/PageDown would otherwise scroll the enclosing sheet or page
  // instead of the field, so intercept them and jump the caret to the
  // start/end of the text. Both key paths reach this one handler.
  void _moveCaretToEdge({required bool forward}) {
    final current = controller;
    if (current == null) return;
    final text = current.text;
    current.selection = TextSelection.collapsed(
      offset: forward ? text.length : 0,
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.pageDown ||
            event.logicalKey == LogicalKeyboardKey.pageUp)) {
      _moveCaretToEdge(
        forward: event.logicalKey == LogicalKeyboardKey.pageDown,
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      ExtendSelectionVerticallyToAdjacentPageIntent:
          CallbackAction<ExtendSelectionVerticallyToAdjacentPageIntent>(
            onInvoke: (intent) {
              _moveCaretToEdge(forward: intent.forward);
              return null;
            },
          ),
    },
    child: Focus(
      canRequestFocus: !isLocked,
      onKeyEvent: _handleKeyEvent,
      // The field must itself be at least a 48 px tap target; the
      // surrounding container is not the semantics node that accessibility
      // checks.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppConstants.minTapTarget,
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          autofocus: autofocus,
          maxLines: maxLines,
          expands: canExpand,
          maxLength: maxLength,
          maxLengthEnforcement: maxLength != null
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
          // Keeps the focused field visible above the keyboard inside a
          // bottom sheet's scroll view.
          scrollPadding: EdgeInsets.only(
            bottom: context.keyboardHeight + AppSize.p24,
          ),
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          enabled: enabled,
          readOnly: readOnly,
          canRequestFocus: !isLocked,
          onTap: onTap,
          style: textStyle,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: hintStyle,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: hasLeading
                  ? 0
                  : (canExpand ? AppSize.p12 : AppSize.p16),
              vertical: AppSize.p12,
            ),
          ),
        ),
      ),
    ),
  );
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.errorText,
    required this.errorStyle,
    required this.controller,
    required this.maxLength,
  });

  final String? errorText;
  final TextStyle errorStyle;
  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: errorText != null
            ? _FieldErrorText(errorText: errorText!, style: errorStyle)
            : const SizedBox.shrink(),
      ),
      AppGap.w(AppSize.p8),
      Flexible(
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => Text(
            AppStrings.charCounter(value.text.characters.length, maxLength),
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),
    ],
  );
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
        .fadeIn(duration: AppDurations.ms200, curve: AppCurves.easeOut)
        .slideY(
          begin: 0.2,
          // Animation fraction: the error text settles back to rest (0).
          end: AppConstants.progressStart,
          duration: AppDurations.ms200,
          curve: AppCurves.easeOut,
        );
  }
}

// The field's label row: label text plus at most one mark. Required wins
// when both flags are set; the two marks are never shown together.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.isRequired = false,
    this.isOptional = false,
  });

  final String label;
  final bool isRequired;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final showOptional = isOptional && !isRequired;

    return Row(
      children: [
        // Label
        Flexible(
          child: Text(
            label,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W700Primary(context),
          ),
        ),
        if (isRequired) ...[
          AppGap.w(AppSize.p4),
          // Required mark
          Text(
            AppStrings.requiredFieldMark,
            semanticsLabel: AppStrings.requiredField,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W700Error(context),
          ),
        ],
        if (showOptional) ...[
          AppGap.w(AppSize.p4),
          // Optional hint
          Text(
            AppStrings.optionalFieldMark,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
      ],
    );
  }
}
