import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppDropdownButton<T> extends StatelessWidget {
  const AppDropdownButton({
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
    this.isExpanded = false,
    this.hint,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool isExpanded;
  final Widget? hint;

  @override
  Widget build(BuildContext context) => DropdownButton<T>(
    value: value,
    items: items,
    onChanged: onChanged,
    isExpanded: isExpanded,
    hint: hint,
    dropdownColor: context.color.secondaryScaffoldBackgroundColor,
    iconEnabledColor: context.color.iconNeutral,
    borderRadius: BorderRadius.circular(AppSize.r8),
    style: AppTextStyles.font14W500Primary(context),
  );
}
