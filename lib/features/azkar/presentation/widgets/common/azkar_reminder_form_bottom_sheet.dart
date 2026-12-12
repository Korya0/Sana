import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/utils/weekday_utils.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class AzkarReminderFormBottomSheet extends StatefulWidget {
  const AzkarReminderFormBottomSheet({
    required this.categoryId,
    required this.categoryName,
    super.key,
    this.showBackButton = false,
  });

  final String categoryId;
  final String categoryName;
  final bool showBackButton;

  @override
  State<AzkarReminderFormBottomSheet> createState() =>
      _AzkarReminderFormSheetState();
}

class _AzkarReminderFormSheetState extends State<AzkarReminderFormBottomSheet> {
  static const List<int> _orderedWeekdays = [6, 7, 1, 2, 3, 4, 5];

  TimeOfDay? _time;
  Set<int> _weekdays = {};
  late final TimeOfDay? _initialTime;
  late final Set<int> _initialWeekdays;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AzkarRemindersCubit>();
    unawaited(cubit.load());
    unawaited(cubit.preparePermission());
    final existing = cubit.state.reminders
        .where((item) => item.categoryId == widget.categoryId)
        .toList();
    if (existing.isNotEmpty) {
      _initialTime = TimeOfDay(
        hour: existing.first.hour,
        minute: existing.first.minute,
      );
      _initialWeekdays = {...existing.first.weekdays};
    } else {
      _initialTime = null;
      _initialWeekdays = const {};
    }
    _time = _initialTime;
    _weekdays = existing.isEmpty
        ? _orderedWeekdays.toSet()
        : {..._initialWeekdays};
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
    if (time == null || _weekdays.isEmpty || !_hasChanges) return;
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
    if (cubit.state.isReady) {
      context.popOnce();
    }
  }

  bool get _hasChanges =>
      _time?.hour != _initialTime?.hour ||
      _time?.minute != _initialTime?.minute ||
      _weekdays.length != _initialWeekdays.length ||
      !_weekdays.containsAll(_initialWeekdays);

  // Delete
  Future<void> _delete() async {
    final cubit = context.read<AzkarRemindersCubit>();
    final result = await cubit.deleteByCategory(widget.categoryId);
    if (!mounted) return;
    if (result is Success<void>) context.popOnce();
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
        final hasExisting = state.reminders.any(
          (item) => item.categoryId == widget.categoryId,
        );
        if (state.needsPermission) {
          return _StatusSheet(
            showBackButton: widget.showBackButton,
            hasExisting: hasExisting,
            onDelete: () => unawaited(_delete()),
            content: AppStateView.notificationPermission(
              onAllow: () =>
                  context.read<AzkarRemindersCubit>().requestPermission(),
            ),
          );
        }
        if (state is AzkarRemindersFailure &&
            state.failure is PermissionFailure) {
          return _StatusSheet(
            showBackButton: widget.showBackButton,
            hasExisting: hasExisting,
            onDelete: () => unawaited(_delete()),
            content: AppStateView.notificationDenied(
              onOpenSettings: () =>
                  context.read<AzkarRemindersCubit>().openSettings(),
            ),
          );
        }
        if (state case AzkarRemindersFailure(:final failure)) {
          return _StatusSheet(
            showBackButton: widget.showBackButton,
            hasExisting: hasExisting,
            onDelete: () => unawaited(_delete()),
            content: AppStateView.error(
              message: failure.message,
              variant: AppStateVariant.sheet,
            ),
          );
        }

        final guidance = state is AzkarRemindersGuidance ? state : null;
        final selectedTime = _time;
        final isSaveEnabled =
            selectedTime != null && _weekdays.isNotEmpty && _hasChanges;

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
                onDelete: () => unawaited(_delete()),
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
                    // System guidance; the form stays usable underneath.
                    if (guidance != null && guidance.needsBatteryOptimization)
                      AppStateView.batteryOptimization(
                        variant: AppStateVariant.inline,
                        onOpenSettings: () => unawaited(
                          context
                              .read<AzkarRemindersCubit>()
                              .requestBatteryOptimizationExemption(),
                        ),
                      ),
                    if (guidance != null && guidance.needsExactAlarm)
                      AppStateView.exactAlarm(
                        variant: AppStateVariant.inline,
                        onOpenSettings: () => unawaited(
                          context
                              .read<AzkarRemindersCubit>()
                              .requestExactAlarms(),
                        ),
                      ),

                    // Time field
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: Icon(
                            AppIcons.clock,
                            size: AppSize.icon32,
                            color: context.color.iconPrimary,
                          ),
                        ),
                        AppGap.w(AppSize.p8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.azkarReminderTime,
                                style: AppTextStyles.font14W500Secondary(
                                  context,
                                ),
                              ),
                              if (selectedTime != null)
                                Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).formatTimeOfDay(selectedTime),
                                  style: AppTextStyles.font24W700Primary(
                                    context,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        AppGap.w(AppSize.p8),
                        AppPressable(
                          semanticLabel: AppStrings.azkarReminderSelectTime,
                          onPressed: _pickTime,
                          child: Container(
                            height: AppSize.h44,
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSize.p12,
                            ),
                            decoration: BoxDecoration(
                              color: context.color.surfaceDisabled,
                              borderRadius: BorderRadius.circular(AppSize.r12),
                            ),
                            child: Text(
                              AppStrings.azkarReminderSelectTime,
                              style: AppTextStyles.font14W700Primary(context),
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

                    // Four days on the first row and three centered below.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final chipWidth =
                            (constraints.maxWidth - AppSize.p4 * 3) / 4;
                        return Wrap(
                          alignment: WrapAlignment.center,
                          spacing: AppSize.p4,
                          runSpacing: AppSize.p4,
                          children: [
                            for (final day in _orderedWeekdays)
                              // _orderedWeekdays only holds 1-7, so the
                              // label is never null here; the pattern keeps
                              // a bad value from rendering a fake Monday.
                              if (WeekdayUtils.label(day) case final dayLabel?)
                                SizedBox(
                                  width: chipWidth,
                                  child: _WeekdayChip(
                                    label: dayLabel,
                                    isSelected: _weekdays.contains(day),
                                    onTap: () => _toggleDay(day),
                                  ),
                                ),
                          ],
                        );
                      },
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

class _StatusSheet extends StatelessWidget {
  const _StatusSheet({
    required this.content,
    required this.showBackButton,
    required this.hasExisting,
    required this.onDelete,
  });

  final Widget content;
  final bool showBackButton;
  final bool hasExisting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Column(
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
          title: AppStrings.azkarReminder,
          isNested: showBackButton,
          onDismiss: () => context.popOnce(showBackButton ? true : null),
          // A saved reminder must be removable even when the permission that
          // would let it be re-created is denied.
          onDelete: hasExisting ? onDelete : null,
          isDeleteEnabled: hasExisting,
        ),
      ),
      const AppDivider(),
      Flexible(
        fit: FlexFit.loose,
        child: SingleChildScrollView(child: content),
      ),
    ],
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
