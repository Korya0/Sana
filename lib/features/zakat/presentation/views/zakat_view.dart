import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_cubit.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_sheet_launcher.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_skeleton_view.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_content.dart';

class ZakatView extends StatelessWidget {
  const ZakatView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ZakatCubit>(
    create: (_) {
      final cubit = sl<ZakatCubit>();
      unawaited(cubit.initialize());
      return cubit;
    },
    child: const _ZakatViewContent(),
  );
}

class _ZakatViewContent extends StatelessWidget {
  const _ZakatViewContent();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ZakatCubit, ZakatState>(
      listenWhen: (previous, current) =>
          current is ZakatReady &&
          current.persistenceFailed &&
          (previous is! ZakatReady || !previous.persistenceFailed),
      listener: (context, state) {
        if (state is! ZakatReady) return;
        AppToast.show(
          context,
          AppStrings.zakatSaveError,
          type: AppToastType.error,
        );
        context.read<ZakatCubit>().acknowledgePersistenceError();
      },
      child: Scaffold(
        body: BlocBuilder<ZakatCubit, ZakatState>(
          builder: (context, state) {
            final cubit = context.read<ZakatCubit>();
            final actions = _buildActions(cubit);

            return CustomScrollView(
              slivers: [
                CommonSliverAppBar(
                  title: AppStrings.zakatTitle,
                  showBack: true,
                  onBackPressed: () => context.pop(),
                  actions: [
                    AppIconButton(
                      icon: AppIcons.info,
                      tooltip: AppStrings.zakatHelpTitle,
                      onPressed: () => ZakatSheetLauncher.openHelp(context),
                    ),
                  ],
                ),
                ..._buildBody(context, state, actions),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    ZakatState state,
    ZakatViewActions actions,
  ) {
    return switch (state) {
      ZakatInitial() || ZakatLoading() => const [ZakatSkeletonView()],
      ZakatFailure(:final message) => [
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return SliverFillRemaining(
              hasScrollBody: false,
              child: AppErrorView(
                isEmbedded: true,
                fillHeight: fillHeight,
                message: message,
                onRetry: context.read<ZakatCubit>().retry,
              ),
            );
          },
        ),
      ],
      ZakatReady() => [
        ZakatViewContent(
          state: state,
          actions: actions,
          onClear: state.hasEntries
              ? () => _confirmClear(context, context.read<ZakatCubit>())
              : null,
        ),
      ],
    };
  }

  ZakatViewActions _buildActions(ZakatCubit cubit) {
    return ZakatViewActions(
      updateCash: cubit.updateCash,
      updateTradeGoods: cubit.updateTradeGoods,
      updateDebtsOwedToMe: cubit.updateDebtsOwedToMe,
      updateDebtsIOwe: cubit.updateDebtsIOwe,
      updateGoldGrams: cubit.updateGoldGrams,
      updateSilverGrams: cubit.updateSilverGrams,
      updateCropKg: cubit.updateCropKg,
      updateCropPricePerKg: cubit.updateCropPricePerKg,
      updateGoldKarat: cubit.updateGoldKarat,
      setGoldIsJewelry: cubit.setGoldIsJewelry,
      setIncludeJewelry: cubit.setIncludeJewelry,
      updateCropIrrigation: cubit.updateCropIrrigation,
      setNisabBasis: cubit.setNisabBasis,
      updateMetalPrice: cubit.updateMetalPrice,
    );
  }

  Future<void> _confirmClear(BuildContext context, ZakatCubit cubit) async {
    final confirmed = await CustomConfirmationDialog.show(
      context: context,
      title: AppStrings.zakatClearTitle,
      message: AppStrings.zakatClearMessage,
      confirmText: AppStrings.zakatClearConfirm,
      cancelText: AppStrings.zakatClearCancel,
    );
    if (confirmed == true) {
      await cubit.clearEntries();
    }
  }
}
