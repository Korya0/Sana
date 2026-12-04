import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

class ZakatSegmentOption<T> {
  const ZakatSegmentOption({required this.value, required this.label});

  final T value;
  final String label;
}

class ZakatSegmentedControl<T> extends StatelessWidget {
  const ZakatSegmentedControl({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  final List<ZakatSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSize.p2),
      decoration: BoxDecoration(
        color: context.color.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r12),
        border: Border.all(
          color: context.color.dividerColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: _Segment<T>(
                option: option,
                isSelected: option.value == selected,
                onChanged: onChanged,
                compact: compact,
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.isSelected,
    required this.onChanged,
    required this.compact,
  });

  final ZakatSegmentOption<T> option;
  final bool isSelected;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? context.color.textOnPrimary
        : context.color.textSecondary;
    final minHeight = compact ? AppSize.p24 + AppSize.p4 : AppSize.h40;
    final style = AppTextStyles.font11W700Primary(
      context,
    ).copyWith(color: foreground);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 1 : AppSize.p2),
      child: AppPressable(
        onPressed: () => onChanged(option.value),
        semanticLabel: option.label,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minHeight: minHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p4,
            vertical: AppSize.p2,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? context.color.actionPrimary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSize.r8),
          ),
          alignment: Alignment.center,
          child: Text(
            option.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ),
    );
  }
}
