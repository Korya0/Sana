import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';

/// The permissions the reminder needs, offered the moment it is turned on.
///
/// Both missing permissions are listed together. The sheet has no
/// "continue" escape hatch: it closes granting the reminder only when
/// both are granted, or dismisses leaving it off. When the notification
/// permission is denied the sheet offers opening the system settings.
class DhikrRepeatPermissionSheet extends StatelessWidget {
  const DhikrRepeatPermissionSheet({super.key});

  /// Shows the sheet and returns whether both permissions were granted.
  /// The caller turns the reminder on only when this is `true`.
  /// Dismissing the sheet returns `null`, which the caller treats as not
  /// granted.
  static Future<bool?> show(
    BuildContext context, {
    required DhikrRepeatCubit cubit,
  }) => AppBottomSheet.show<bool>(
    context: context,
    isDismissible: true,
    child: BlocProvider<DhikrRepeatCubit>.value(
      value: cubit,
      child: const DhikrRepeatPermissionSheet(),
    ),
  );

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<DhikrRepeatCubit, DhikrRepeatState>(
    listenWhen: (previous, current) {
      if (current is! DhikrRepeatReady) return false;
      final previousReady = previous is DhikrRepeatReady ? previous : null;
      if (previousReady == null) return false;
      // Both permissions granted: the reminder may turn on
      final wasMissing =
          previousReady.needsNotificationPermission ||
          previousReady.needsBatteryOptimization;
      final stillMissing =
          current.needsNotificationPermission ||
          current.needsBatteryOptimization;
      return wasMissing && !stillMissing;
    },
    listener: (context, state) {
      if (state is! DhikrRepeatReady) return;
      context.popOnce(true);
    },
    child: BlocBuilder<DhikrRepeatCubit, DhikrRepeatState>(
      builder: (context, state) {
        final ready = state is DhikrRepeatReady ? state : null;
        final cubit = context.read<DhikrRepeatCubit>();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSize.p16,
                end: AppSize.p16,
                top: AppSize.p8,
              ),
              child: AppSheetHeader(
                title: AppStrings.dhikrRepeatPermissionSheetTitle,
                onDismiss: () => context.popOnce(false),
              ),
            ),
            const AppDivider(),
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSize.p16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.dhikrRepeatPermissionSheetBody,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),

                    // Missing permissions only
                    if (ready != null && ready.needsNotificationPermission) ...[
                      AppGap.h(AppSize.p12),
                      if (ready.notificationDenied)
                        AppStateView.notificationDenied(
                          variant: AppStateVariant.inline,
                          onOpenSettings: () => unawaited(
                            cubit.openNotificationSettings(),
                          ),
                        )
                      else
                        AppStateView.notificationPermission(
                          variant: AppStateVariant.inline,
                          onAllow: () => unawaited(
                            cubit.requestNotificationPermission(),
                          ),
                        ),
                    ],
                    if (ready != null && ready.needsBatteryOptimization) ...[
                      AppGap.h(AppSize.p12),
                      AppStateView.batteryOptimization(
                        variant: AppStateVariant.inline,
                        onOpenSettings: () => unawaited(
                          cubit.requestBatteryOptimizationExemption(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
