import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';

/// The permissions the reminder needs, offered the moment it is turned on.
///
/// It follows the app's reminder sheet: the missing permission as an inline
/// guidance card with the button that asks for it. Saying no blocks nothing;
/// the reminder is turned on either way and the screen keeps the same cards
/// under the switch.
class DhikrRepeatPermissionSheet extends StatelessWidget {
  const DhikrRepeatPermissionSheet({super.key});

  static Future<void> show(
    BuildContext context, {
    required DhikrRepeatCubit cubit,
  }) => AppBottomSheet.show<void>(
    context: context,
    child: BlocProvider<DhikrRepeatCubit>.value(
      value: cubit,
      child: const DhikrRepeatPermissionSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DhikrRepeatCubit, DhikrRepeatState>(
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
                  onDismiss: () => context.popOnce(),
                ),
              ),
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

                      // Only what is actually missing, one card each
                      if (ready != null &&
                          ready.needsNotificationPermission) ...[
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
                      AppGap.h(AppSize.p16),
                      AppButton(
                        label: AppStrings.dhikrRepeatPermissionSheetContinue,
                        isExpanded: true,
                        onPressed: () => context.popOnce(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
}
