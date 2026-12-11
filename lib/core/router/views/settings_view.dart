import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/views/settings_appearance_section.dart';
import 'package:sana/core/router/views/settings_qibla_section.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';

// Temporarily in core/router until a shell feature hosts it.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeState>(
    builder: (context, state) {
      final mode = state.mode;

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
            SettingsAppearanceSection(
              mode: mode,
              onChanged: (newMode) =>
                  context.read<ThemeCubit>().changeTheme(newMode),
            ),
            // Qibla
            SettingsQiblaSection(
              onTap: () => context.push(AppRoutes.qiblaView),
            ),
            // Bottom clearance inside the scroll extent (sbp + gesture inset).
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: AppSize.sbp + context.bottomPadding,
              ),
              sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),
          ],
        ),
      );
    },
  );
}
