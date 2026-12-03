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
    super.key,
  });

  final List<ZakatSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSize.p4),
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
  });

  final ZakatSegmentOption<T> option;
  final bool isSelected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? context.color.textOnPrimary
        : context.color.textSecondary;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p2),
      child: AppPressable(
        onPressed: () => onChanged(option.value),
        semanticLabel: option.label,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minHeight: AppSize.h48),
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p8,
            vertical: AppSize.p8,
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W700Primary(
              context,
            ).copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
