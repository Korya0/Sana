import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/layout/app_screen_bottom_inset.dart';
import 'package:sana/core/widgets/sections/settings_appearance_section.dart';
import 'package:sana/core/widgets/sections/settings_qibla_section.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeState>(
    builder: (context, _) {
      final mode = context.read<ThemeCubit>().currentMode;

      return Scaffold(
        body: CustomScrollView(
          slivers: [
            const CommonSliverAppBar(
              title: AppStrings.settingsTab,
              showBack: false,
              // The screen has no long content to scroll, so the bar stays.
              isPinned: true,
            ),
            // Settings
            SettingsAppearanceSection(mode: mode),
            // Qibla
            const SettingsQiblaSection(),
          ],
        ),
        bottomNavigationBar: const AppScreenBottomInset(),
      );
    },
  );
}
