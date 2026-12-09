import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';

// In-book search field shown between the top bar and the pages.
class MaktabaReaderSearchField extends StatelessWidget {
  const MaktabaReaderSearchField({
    required this.onClose,
    required this.onChanged,
    super.key,
  });

  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      bottom: AppSize.p8,
    ),
    child: AppTextField(
      autofocus: true,
      hint: AppStrings.maktabaReaderSearchHint,
      leading: Icon(
        AppIcons.search,
        size: AppSize.icon20,
        color: context.color.iconSecondary,
      ),
      trailing: AppIconButton(
        icon: AppIcons.close,
        tooltip: AppStrings.maktabaCloseSearch,
        onPressed: onClose,
      ),
      onChanged: onChanged,
    ),
  );
}
