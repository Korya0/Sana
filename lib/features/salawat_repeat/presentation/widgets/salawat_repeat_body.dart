import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_time.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_fade_in.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_permission_bottom_sheet.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_reminder_card.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_sound_section.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_window_section.dart';

class SalawatRepeatBody extends StatelessWidget {
  const SalawatRepeatBody({
    required this.settings,
    required this.playing,
    required this.hasPermissionGap,
    super.key,
  });

  final SalawatRepeatSettingsEntity settings;
  final SalawatRepeatSound? playing;
  final bool hasPermissionGap;

  void _selectCustom(BuildContext context) {
    if (settings.window == SalawatRepeatWindow.custom) return;
    final cubit = context.read<SalawatRepeatCubit>();
    unawaited(cubit.setWindow(SalawatRepeatWindow.custom));
    unawaited(
      cubit.setCustomStart(SalawatRepeatConstants.customDefaultStartMinute),
    );
    unawaited(
      cubit.setCustomEnd(SalawatRepeatConstants.customDefaultEndMinute),
    );
  }

  Future<void> _pick(
    BuildContext context, {
    required int current,
    required ValueChanged<int> onChanged,
  }) async {
    final picked = await AppTimePicker.show(
      context,
      initialTime: SalawatRepeatTime.toTimeOfDay(current),
    );
    if (picked == null) return;
    onChanged(SalawatRepeatTime.fromTimeOfDay(picked));
  }

  // Grant permission before enabling
  Future<void> _onToggle(BuildContext context, bool isEnabled) async {
    final cubit = context.read<SalawatRepeatCubit>();
    if (isEnabled && hasPermissionGap) {
      final granted = await SalawatRepeatPermissionBottomSheet.show(
        context,
        cubit: cubit,
      );
      if (!context.mounted) return;
      if (granted != true) return;
    }
    await cubit.setEnabled(isEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SalawatRepeatCubit>();

    return Padding(
      padding: AppSize.shp.copyWith(
        top: AppSize.p8,
        bottom: MediaQuery.paddingOf(context).bottom,
      ),
      child: SalawatRepeatFadeIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Reminder section
            const AppSectionHeader(
              title: AppStrings.azkarReminder,
            ),
            AppGap.h(AppSize.p8),
            SalawatRepeatReminderCard(
              settings: settings,
              onToggled: (value) => unawaited(_onToggle(context, value)),
              onIntervalChanged: (minutes) =>
                  unawaited(cubit.setInterval(minutes)),
            ),
            AppGap.h(AppSize.p12),

            // Sound section
            SalawatRepeatSoundSection(
              selected: settings.sound,
              playing: playing,
              onSelected: (sound) => unawaited(cubit.selectSound(sound)),
              onPreviewEnded: () => unawaited(cubit.stopPreview()),
            ),

            AppGap.h(AppSize.p24),

            // Activation period section
            SalawatRepeatWindowSection(
              settings: settings,
              onAllDayPressed: () =>
                  unawaited(cubit.setWindow(SalawatRepeatWindow.allDay)),
              onTenToTenPressed: () =>
                  unawaited(cubit.setWindow(SalawatRepeatWindow.tenToTen)),
              onCustomPressed: () => _selectCustom(context),
              onStartPressed: () => unawaited(
                _pick(
                  context,
                  current: settings.customStartMinute,
                  onChanged: (minute) =>
                      unawaited(cubit.setCustomStart(minute)),
                ),
              ),
              onEndPressed: () => unawaited(
                _pick(
                  context,
                  current: settings.customEndMinute,
                  onChanged: (minute) => unawaited(cubit.setCustomEnd(minute)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
