import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_permission_state.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class AzkarReminderFormSheet extends StatefulWidget {
  const AzkarReminderFormSheet({
    required this.categoryId,
    required this.categoryName,
    super.key,
    this.showBackButton = false,
  });

  final String categoryId;
  final String categoryName;
  final bool showBackButton;

  @override
  State<AzkarReminderFormSheet> createState() => _AzkarReminderFormSheetState();
}

class _AzkarReminderFormSheetState extends State<AzkarReminderFormSheet> {
  static const List<int> _orderedWeekdays = [6, 7, 1, 2, 3, 4, 5];

  TimeOfDay? _time;
  Set<int> _weekdays = {};

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AzkarRemindersCubit>();
    cubit.load();
    unawaited(cubit.preparePermission());
    final existing = cubit.state.reminders
        .where((item) => item.categoryId == widget.categoryId)
        .toList();
    if (existing.isNotEmpty) {
      _time = TimeOfDay(
        hour: existing.first.hour,
        minute: existing.first.minute,
      );
      _weekdays = existing.first.weekdays;
    }
  }

  // Pick time
  Future<void> _pickTime() async {
    final picked = await AppTimePicker.show(context, initialTime: _time);
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  // Toggle day
  void _toggleDay(int day) {
    setState(() {
      final next = {..._weekdays};
      if (next.contains(day)) {
        next.remove(day);
      } else {
        next.add(day);
      }
      _weekdays = next;
    });
  }

  // Save
  Future<void> _save() async {
    final time = _time;
    if (time == null || _weekdays.isEmpty) return;
    final cubit = context.read<AzkarRemindersCubit>();
    await cubit.save(
      categoryId: widget.categoryId,
      categoryName: widget.categoryName,
      hour: time.hour,
      minute: time.minute,
      weekdays: _weekdays,
      now: DateTime.now(),
    );
    if (!mounted) return;
    if (cubit.state.status == AzkarRemindersStatus.ready) {
      context.popOnce();
    }
  }

  // Delete
  void _delete() {
    unawaited(
      context.read<AzkarRemindersCubit>().deleteByCategory(widget.categoryId),
    );
    context.popOnce();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.showBackButton,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      context.popOnce(true);
    },
    child: BlocBuilder<AzkarRemindersCubit, AzkarRemindersState>(
      builder: (context, state) {
        if (state.status == AzkarRemindersStatus.permissionRequired) {
          return AppPermissionState.notificationPermission(
            onAllow: () =>
                context.read<AzkarRemindersCubit>().requestPermission(),
          );
        }
        if (state.status == AzkarRemindersStatus.failure &&
            state.message == AppStrings.notificationDeniedTitle) {
          return AppPermissionState.notificationDenied(
            onOpenSettings: () =>
                context.read<AzkarRemindersCubit>().openSettings(),
          );
        }
        if (state.status == AzkarRemindersStatus.failure &&
            state.message != null) {
          return AppErrorView(message: state.message!);
        }

        final selectedTime = _time;
        final isSaveEnabled = selectedTime != null && _weekdays.isNotEmpty;
        final hasExisting = state.reminders.any(
          (item) => item.categoryId == widget.categoryId,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSize.p16,
                end: AppSize.p16,
                top: AppSize.p8,
              ),
              child: AppSheetHeader(
                title: AppStrings.azkarReminder,
                isNested: widget.showBackButton,
                onDismiss: () =>
                    context.popOnce(widget.showBackButton ? true : null),
                onDelete: _delete,
                isDeleteEnabled: hasExisting,
                onSave: _save,
                isSaveEnabled: isSaveEnabled,
              ),
            ),
            const AppDivider(),

            // Body
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSize.p16,
                  vertical: AppSize.p16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Time field
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.azkarReminderTime,
                            style: AppTextStyles.font14W700Primary(context),
                          ),
                        ),
                        AppPressable(
                          onPressed: _pickTime,
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              selectedTime != null
                                  ? MaterialLocalizations.of(
                                      context,
                                    ).formatTimeOfDay(selectedTime)
                                  : AppStrings.azkarReminderSelectTime,
                              style: selectedTime != null
                                  ? AppTextStyles.font16W700Primary(context)
                                  : AppTextStyles.font14W500Brand(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppGap.h(AppSize.p12),
                    const AppDivider(),
                    AppGap.h(AppSize.p12),

                    // Repeat days label
                    Text(
                      AppStrings.azkarReminderDays,
                      style: AppTextStyles.font14W700Primary(context),
                    ),
                    AppGap.h(AppSize.p12),

                    // Weekdays row (7 days side by side)
                    Row(
                      children: [
                        for (var i = 0; i < _orderedWeekdays.length; i++) ...[
                          if (i > 0) AppGap.w(AppSize.p4),
                          Expanded(
                            child: _WeekdayChip(
                              label: AppStrings.weekdayLabel(
                                _orderedWeekdays[i],
                              ),
                              isSelected: _weekdays.contains(
                                _orderedWeekdays[i],
                              ),
                              onTap: () => _toggleDay(_orderedWeekdays[i]),
                            ),
                          ),
                        ],
                      ],
                    ),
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

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: AppPressable(
      onPressed: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: AppSize.p2,
          vertical: AppSize.p8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? context.color.primary
              : AppColorsCommon.transparent,
          border: Border.all(
            color: isSelected
                ? context.color.primary
                : context.color.dividerColor,
            width: AppSize.borderWidth,
          ),
          borderRadius: BorderRadius.circular(AppSize.r8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: AppConstants.maxOneLine,
            style: isSelected
                ? AppTextStyles.font11W700OnPrimary(context)
                : AppTextStyles.font11W700Primary(context),
          ),
        ),
      ),
    ),
  );
}
