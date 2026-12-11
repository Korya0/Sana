import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/overlays/app_dropdown_button.dart';

class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({
    required this.mode,
    required this.onChanged,
    super.key,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: ListTile(
      title: const Text(AppStrings.generalAppearance),
      titleTextStyle: AppTextStyles.font14W700Primary(context),
      trailing: AppDropdownButton<ThemeMode>(
        value: mode,
        items: <DropdownMenuItem<ThemeMode>>[
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.system,
            child: Text(
              AppStrings.themeSystem,
              style: AppTextStyles.font14W500Primary(context),
            ),
          ),
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.light,
            child: Text(
              AppStrings.themeLight,
              style: AppTextStyles.font14W500Primary(context),
            ),
          ),
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.dark,
            child: Text(
              AppStrings.themeDark,
              style: AppTextStyles.font14W500Primary(context),
            ),
          ),
        ],
        onChanged: (ThemeMode? newMode) {
          if (newMode == null) return;
          onChanged(newMode);
        },
      ),
    ),
  );
}
