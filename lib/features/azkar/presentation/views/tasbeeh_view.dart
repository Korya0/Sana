import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/azkar/presentation/utils/haptic_feedback.dart';
import 'package:sana/features/azkar/presentation/utils/tasbeeh_actions_flow.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_dialog.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_settings_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/common/volume_counter_binding.dart';
import 'package:sana/features/azkar/presentation/widgets/tasbeeh/tasbeeh_loaded_body.dart';
import 'package:sana/features/azkar/presentation/widgets/tasbeeh/tasbeeh_reader_skeleton.dart';

class TasbeehView extends StatelessWidget {
  const TasbeehView({super.key, this.initialSelectedItemId});

  final String? initialSelectedItemId;

  Future<void> _openAdd(BuildContext context) async {
    await TasbeehActionsFlow.openAdd(context, context.read<TasbeehCubit>());
  }

  Future<void> _addPreset(BuildContext context, String text) async {
    await TasbeehActionsFlow.addPreset(
      context,
      context.read<TasbeehCubit>(),
      text,
    );
  }

  Future<void> _openOptions(BuildContext context) =>
      TasbeehActionsFlow.openOptions(
        context,
        context.read<TasbeehCubit>(),
        onSelect: (id) async => context.read<TasbeehCubit>().selectItem(id),
      );

  Future<void> _openReadingSettings(BuildContext context) async {
    var openGuidance = false;
    await AppBottomSheet.show<void>(
      context: context,
      child: BlocProvider.value(
        value: context.read<AzkarTasbeehSettingsCubit>(),
        child: ReadingSettingsBottomSheet(
          onOpenGuidance: () => openGuidance = true,
        ),
      ),
    );
    if (openGuidance && context.mounted) {
      await AzkarHelpDialog.show(context, scope: AzkarHelpScope.tasbeeh);
    }
  }

  Future<void> _handleVolumeUp(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;

    final item = state.selectedItem;
    if (item == null) return;

    final result = await cubit.increment(item.id);
    if (!context.mounted) return;
    playIncrementHapticFeedback(context, result);
  }

  Future<void> _handleVolumeDown(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final state = cubit.state;
    if (state is! TasbeehLoaded) return;

    final item = state.selectedItem;
    if (item == null) return;

    final changed = await cubit.decrement(item.id);
    if (!context.mounted || !changed) return;
    playDecrementHapticFeedback(context);
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<TasbeehCubit>(
        create: (context) {
          final cubit = sl<TasbeehCubit>();
          unawaited(cubit.loadItems(selectedItemId: initialSelectedItemId));
          return cubit;
        },
      ),
      BlocProvider<AzkarTasbeehSettingsCubit>(
        create: (context) {
          final cubit = sl<AzkarTasbeehSettingsCubit>();
          unawaited(cubit.loadSettings());
          return cubit;
        },
      ),
    ],
    child: Builder(
      builder: (context) => BlocSelector<TasbeehCubit, TasbeehState, bool>(
        selector: (state) =>
            state is TasbeehLoaded && state.selectedItem != null,
        builder: (context, canCount) => VolumeCounterBinding(
          canCount: canCount,
          onUp: () => unawaited(_handleVolumeUp(context)),
          onDown: () => unawaited(_handleVolumeDown(context)),
          child: Scaffold(
            body: CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              slivers: [
                // Header
                CommonSliverAppBar(
                  title: AppStrings.tasbeehTitle,
                  isPinned: true,
                  actions: [
                    // Reading settings only
                    AppIconButton(
                      icon: AppIcons.more,
                      tooltip: AppStrings.readingSettingsTitle,
                      onPressed: () => unawaited(_openReadingSettings(context)),
                    ),
                  ],
                ),
                // Body
                SliverLayoutBuilder(
                  builder: (context, sliverConstraints) {
                    // Use the real space below the pinned app bar so the error
                    // state cannot inflate the outer scroll extent.
                    // Subtract the bottom clearance (p32 + gesture inset) so
                    // fitting states never scroll under the gesture bar.
                    final fillHeight =
                        sliverConstraints.remainingPaintExtent -
                        (AppSize.p32 + context.bottomPadding);
                    return BlocBuilder<TasbeehCubit, TasbeehState>(
                      builder: (context, state) => switch (state) {
                        TasbeehLoaded(:final items, :final selectedItem)
                            when items.isNotEmpty && selectedItem != null =>
                          TasbeehLoadedBody(
                            selectedItem: selectedItem,
                            fillHeight: fillHeight,
                            onAdd: () => unawaited(_openAdd(context)),
                            onOpenList: () => unawaited(_openOptions(context)),
                          ),
                        TasbeehLoaded() => SliverToBoxAdapter(
                          child: SizedBox(
                            height: fillHeight,
                            child: Padding(
                              padding: AppSize.shp.copyWith(
                                top: AppSize.p8,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: AppSize.w640,
                                  ),
                                  child: TasbeehCard(
                                    presets: TasbeehCard.initialPresets,
                                    onCreateTasbeeh: () =>
                                        unawaited(_openAdd(context)),
                                    onChangeTasbeeh: _noop,
                                    onPresetSelected: (text) =>
                                        unawaited(_addPreset(context, text)),
                                    onCount: _noop,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        TasbeehError(:final message) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppStateView.error(
                            message: message,
                            onRetry: () => unawaited(
                              context.read<TasbeehCubit>().loadItems(),
                            ),
                            fillHeight: fillHeight,
                          ),
                        ),
                        // Loading
                        TasbeehInitial() ||
                        TasbeehLoading() => SliverToBoxAdapter(
                          child: TasbeehReaderSkeleton(
                            fillHeight: fillHeight,
                          ),
                        ),
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void _noop() {}
