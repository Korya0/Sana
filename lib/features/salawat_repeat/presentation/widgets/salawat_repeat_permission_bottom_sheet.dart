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
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';

class SalawatRepeatPermissionBottomSheet extends StatelessWidget {
  const SalawatRepeatPermissionBottomSheet({super.key});

  /// Shows the sheet; `true` only when every shown permission is granted.
  static Future<bool?> show(
    BuildContext context, {
    required SalawatRepeatCubit cubit,
  }) => AppBottomSheet.show<bool>(
    context: context,
    isDismissible: true,
    child: BlocProvider<SalawatRepeatCubit>.value(
      value: cubit,
      child: const SalawatRepeatPermissionBottomSheet(),
    ),
  );

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SalawatRepeatCubit, SalawatRepeatState>(
    listenWhen: (previous, current) {
      if (current is! SalawatRepeatReady) return false;
      final previousReady = previous is SalawatRepeatReady ? previous : null;
      if (previousReady == null) return false;
      // All permissions granted: the reminder may turn on
      return previousReady.hasPermissionGap && !current.hasPermissionGap;
    },
    listener: (context, state) {
      if (state is! SalawatRepeatReady) return;
      context.popOnce(true);
    },
    child: BlocBuilder<SalawatRepeatCubit, SalawatRepeatState>(
      buildWhen: (previous, current) {
        if (previous is! SalawatRepeatReady || current is! SalawatRepeatReady) {
          return previous.runtimeType != current.runtimeType;
        }
        return previous.needsNotificationPermission !=
                current.needsNotificationPermission ||
            previous.notificationDenied != current.notificationDenied ||
            previous.needsBatteryOptimization !=
                current.needsBatteryOptimization ||
            previous.needsExactAlarm != current.needsExactAlarm;
      },
      builder: (context, state) {
        final ready = state is SalawatRepeatReady ? state : null;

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
                title: AppStrings.salawatRepeatPermissionSheetTitle,
                onDismiss: () => context.popOnce(false),
              ),
            ),
            const AppDivider(),
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSize.p16),
                child: _PermissionContent(ready: ready),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _PermissionContent extends StatelessWidget {
  const _PermissionContent({required this.ready});

  final SalawatRepeatReady? ready;

  @override
  Widget build(BuildContext context) {
    final ready = this.ready;
    final cubit = context.read<SalawatRepeatCubit>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.salawatRepeatPermissionSheetBody,
          style: AppTextStyles.font12W500Secondary(context),
        ),

        // Missing permissions only
        if (ready != null && ready.needsNotificationPermission) ...[
          AppGap.h(AppSize.p12),
          if (ready.notificationDenied)
            AppStateView.notificationDenied(
              variant: AppStateVariant.inline,
              onOpenSettings: () => unawaited(cubit.openNotificationSettings()),
            )
          else
            AppStateView.notificationPermission(
              variant: AppStateVariant.inline,
              onAllow: () => unawaited(cubit.requestNotificationPermission()),
            ),
        ],
        if (ready != null && ready.needsBatteryOptimization) ...[
          AppGap.h(AppSize.p12),
          AppStateView.batteryOptimization(
            variant: AppStateVariant.inline,
            onOpenSettings: () =>
                unawaited(cubit.requestBatteryOptimizationExemption()),
          ),
        ],
        if (ready != null && ready.needsExactAlarm) ...[
          AppGap.h(AppSize.p12),
          AppStateView.exactAlarm(
            variant: AppStateVariant.inline,
            onOpenSettings: () => unawaited(cubit.requestExactAlarms()),
          ),
        ],
      ],
    );
  }
}
