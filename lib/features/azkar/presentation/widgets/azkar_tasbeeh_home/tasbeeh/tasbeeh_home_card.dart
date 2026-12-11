import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/states/app_state_strip.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_state.dart';
import 'package:sana/features/azkar/presentation/utils/tasbeeh_actions_flow.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_counting_skeleton.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_initial_skeleton.dart';

class TasbeehHomeCard extends StatelessWidget {
  const TasbeehHomeCard({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: AppSize.w640),
      child: BlocProvider<TasbeehCubit>(
        create: (context) {
          final cubit = sl<TasbeehCubit>();
          unawaited(cubit.loadItems());
          return cubit;
        },
        child: const _TasbeehHomeCardBody(),
      ),
    ),
  );
}

class _TasbeehHomeCardBody extends StatefulWidget {
  const _TasbeehHomeCardBody();

  @override
  State<_TasbeehHomeCardBody> createState() => _TasbeehHomeCardBodyState();
}

class _TasbeehHomeCardBodyState extends State<_TasbeehHomeCardBody> {
  String? _lastZikr;

  Future<void> _openAdd(BuildContext context) async {
    final cubit = context.read<TasbeehCubit>();
    final id = await TasbeehActionsFlow.openAdd(context, cubit);
    if (id == null || !context.mounted) return;

    await _openScreen(context, cubit, selectedItemId: id);
  }

  Future<void> _addPreset(BuildContext context, String text) async {
    final cubit = context.read<TasbeehCubit>();
    final id = await TasbeehActionsFlow.addPreset(
      context,
      cubit,
      text,
      targetCount: tasbeehDotCount,
    );
    if (id == null || !context.mounted) return;

    await _openScreen(context, cubit, selectedItemId: id);
  }

  Future<void> _openScreen(
    BuildContext context,
    TasbeehCubit cubit, {
    String? selectedItemId,
  }) async {
    await context.pushNamed(AppRoutes.tasbeehView, extra: selectedItemId);
    if (context.mounted) {
      unawaited(cubit.loadItems());
    }
  }

  Future<void> _openAll(BuildContext context) {
    final cubit = context.read<TasbeehCubit>();

    return TasbeehActionsFlow.openOptions(
      context,
      cubit,
      onSelect: (id) => _openScreen(context, cubit, selectedItemId: id),
      onAdded: (id) => _openScreen(context, cubit, selectedItemId: id),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TasbeehCubit, TasbeehState>(
        listener: (context, state) {
          if (state is TasbeehLoaded) {
            _lastZikr = state.items.isNotEmpty
                ? state.recentItems.first.text
                : null;
          }
        },
        builder: (context, state) {
          final cubit = context.read<TasbeehCubit>();

          return switch (state) {
            TasbeehLoaded(:final items, :final recentItems) => () {
              final recentItem = items.isNotEmpty ? recentItems.first : null;
              return TasbeehCard(
                presets: TasbeehCard.initialPresets,
                selectedZikr: recentItem?.text,
                count: recentItem?.currentCount ?? 0,
                target: recentItem?.targetCount,
                onCreateTasbeeh: () => unawaited(_openAdd(context)),
                onChangeTasbeeh: () => unawaited(_openAll(context)),
                onPresetSelected: (text) =>
                    unawaited(_addPreset(context, text)),
                onCount: recentItem == null
                    ? () {}
                    : () => unawaited(
                        _openScreen(
                          context,
                          cubit,
                          selectedItemId: recentItem.id,
                        ),
                      ),
              );
            }(),
            TasbeehError(:final message) => AppStateStrip(
              message: message,
              onRetry: () => unawaited(cubit.loadItems()),
            ),
            TasbeehInitial() || TasbeehLoading() =>
              _lastZikr != null
                  ? TasbeehCountingSkeleton(zikr: _lastZikr!)
                  : const TasbeehInitialSkeleton(
                      presets: TasbeehCard.initialPresets,
                    ),
          };
        },
      );
}
