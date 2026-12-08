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
    items: [for (final item in items) _resolveItem(item)],
    onChanged: onChanged,
    isExpanded: isExpanded,
    hint: hint,
    // The popup resolves its surface itself (canvasColor = surface), so an
    // open menu follows a live theme switch. A color passed here is captured
    // when the menu opens and would keep the old theme.
    iconEnabledColor: context.color.iconNeutral,
    borderRadius: BorderRadius.circular(AppSize.r8),
    style: AppTextStyles.font14W500Primary(context),
  );

  // Rebuilds the item text style inside the popup so it follows the theme.
  DropdownMenuItem<T> _resolveItem(DropdownMenuItem<T> item) =>
      DropdownMenuItem<T>(
        key: item.key,
        value: item.value,
        enabled: item.enabled,
        onTap: item.onTap,
        alignment: item.alignment,
        child: _LiveTextStyle(child: item.child),
      );
}

class _LiveTextStyle extends StatelessWidget {
  const _LiveTextStyle({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: AppTextStyles.font14W500Primary(context),
    child: child,
  );
}
