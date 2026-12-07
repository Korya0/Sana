import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_dropdown_button.dart';

class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({required this.mode, super.key});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: ListTile(
      title: const Text(AppStrings.generalAppearance),
      trailing: AppDropdownButton<ThemeMode>(
        value: mode,
        items: const <DropdownMenuItem<ThemeMode>>[
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.system,
            child: Text(AppStrings.themeSystem),
          ),
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.light,
            child: Text(AppStrings.themeLight),
          ),
          DropdownMenuItem<ThemeMode>(
            value: ThemeMode.dark,
            child: Text(AppStrings.themeDark),
          ),
        ],
        onChanged: (ThemeMode? newMode) {
          if (newMode == null) return;
          context.read<ThemeCubit>().changeTheme(newMode);
        },
      ),
    ),
  );
}
