import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_state.dart';
import 'package:sana/features/azkar/presentation/widgets/common/font_size_section.dart';
import 'package:sana/features/azkar/presentation/widgets/common/haptic_feedback_toggle_tile.dart';
import 'package:sana/features/azkar/presentation/widgets/common/volume_button_count_toggle_tile.dart';

class AzkarTasbeehSettingsSection extends StatelessWidget {
  const AzkarTasbeehSettingsSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<AzkarTasbeehSettingsCubit, AzkarTasbeehSettingsState>(
        listenWhen: (previous, current) =>
            previous is! AzkarTasbeehSettingsError &&
            current is AzkarTasbeehSettingsError,
        listener: (context, state) {
          if (state is AzkarTasbeehSettingsError) {
            AppToast.show(
              context,
              state.failure.message,
              type: AppToastType.error,
            );
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HapticFeedbackToggleTile(showErrorToast: false),
            AppGap.h(AppSize.p8),
            const VolumeButtonCountToggleTile(showErrorToast: false),
            AppGap.h(AppSize.p16),
            Text(
              AppStrings.fontSize,
              style: AppTextStyles.font13W700Primary(context),
            ),
            AppGap.h(AppSize.p8),
            const FontSizeSection(),
          ],
        ),
      );
}
