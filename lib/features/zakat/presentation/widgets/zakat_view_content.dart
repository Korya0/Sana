import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/services/clipboard/clipboard_copy.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_item_tile.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_items_grid.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_calculation_settings_card.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_result_card.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_sheet_launcher.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';

class ZakatViewContent extends StatelessWidget {
  const ZakatViewContent({
    required this.state,
    required this.actions,
    this.onClear,
    super.key,
  });

  final ZakatReady state;
  final ZakatViewActions actions;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final status = ZakatStatusBuilder.build(state);
    final entries = state.entries;
    final result = state.result;

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSize.p20,
        AppSize.p16,
        AppSize.p20,
        AppSize.p32,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: ZakatCalculationSettingsCard(
              prices: state.prices,
              nisabBasis: entries.nisabBasis,
              nisabValue: result.nisabValue,
              onNisabBasisChanged: actions.setNisabBasis,
              onEditPrices: () => ZakatSheetLauncher.openPrices(
                context,
                state: state,
                actions: actions,
              ),
            ),
          ),
          SliverToBoxAdapter(child: AppGap.h(AppSize.p12)),
          SliverToBoxAdapter(
            child: ZakatResultCard(
              result: result,
              status: status,
              onCopy: () => _copy(context),
              onBreakdown: () =>
                  ZakatSheetLauncher.openBreakdown(context, state: state),
            ),
          ),
          SliverToBoxAdapter(child: AppGap.h(AppSize.p24)),
          SliverToBoxAdapter(
            child: AppSectionHeader(
              title: AppStrings.zakatItemsSection,
              trailing: onClear == null
                  ? null
                  : AppTextButton(
                      label: AppStrings.zakatClearTitle,
                      icon: AppIcons.delete,
                      onPressed: onClear,
                    ),
            ),
          ),
          SliverToBoxAdapter(child: AppGap.h(AppSize.p12)),
          SliverToBoxAdapter(
            child: ZakatItemsGrid(
              tiles: [
                ZakatItemTile(
                  title: AppStrings.zakatCash,
                  value: _moneyValue(entries.cash),
                  isActive: entries.cash > 0,
                  onTap: () => ZakatSheetLauncher.openCash(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
                ZakatItemTile(
                  title: AppStrings.zakatTradeGoods,
                  value: _moneyValue(entries.tradeGoods),
                  isActive: entries.tradeGoods > 0,
                  onTap: () => ZakatSheetLauncher.openTradeGoods(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
                ZakatItemTile(
                  title: AppStrings.zakatSilver,
                  value: _silverValue(state),
                  isActive: entries.silverGrams > 0,
                  onTap: () => ZakatSheetLauncher.openSilver(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
                ZakatItemTile(
                  title: AppStrings.zakatGold,
                  value: _goldValue(state),
                  isActive: entries.countedGoldGrams > 0,
                  onTap: () => ZakatSheetLauncher.openGold(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
                ZakatItemTile(
                  title: AppStrings.zakatDebts,
                  value: _debtsValue(state),
                  isActive: entries.debtsOwedToMe > 0 || entries.debtsIOwe > 0,
                  onTap: () => ZakatSheetLauncher.openDebts(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
                ZakatItemTile(
                  title: AppStrings.zakatCrops,
                  value: _cropValue(state),
                  isActive: entries.hasCrop,
                  onTap: () => ZakatSheetLauncher.openCrops(
                    context,
                    state: state,
                    actions: actions,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context) async {
    final amount = ZakatNumberFormatter.amount(state.result.total);
    final succeeded = await copyText(
      context,
      amount,
      errorMessage: AppStrings.zakatCopyError,
    );
    if (succeeded && context.mounted) {
      AppToast.show(
        context,
        AppStrings.zakatCopySuccess(
          ZakatNumberFormatter.withCurrency(state.result.total),
        ),
      );
    }
  }

  static String? _moneyValue(double value) =>
      value > 0 ? ZakatNumberFormatter.withCurrency(value) : null;

  static String? _debtsValue(ZakatReady state) {
    final owedToMe = state.entries.debtsOwedToMe;
    final iOwe = state.entries.debtsIOwe;
    if (owedToMe <= 0 && iOwe <= 0) return null;
    final parts = <String>[];
    if (owedToMe > 0) {
      parts.add(
        '${AppStrings.zakatDebtsOwedToMe}: ${ZakatNumberFormatter.withCurrency(owedToMe)}',
      );
    }
    if (iOwe > 0) {
      parts.add(
        '${AppStrings.zakatDebtsIOwe}: ${ZakatNumberFormatter.withCurrency(iOwe)}',
      );
    }
    return parts.join(' · ');
  }

  static String? _goldValue(ZakatReady state) {
    final grams = state.entries.countedGoldGrams;
    if (grams <= 0) return null;
    return ZakatNumberFormatter.withCurrency(state.result.goldValue);
  }

  static String? _silverValue(ZakatReady state) {
    final grams = state.entries.silverGrams;
    if (grams <= 0) return null;
    return ZakatNumberFormatter.withCurrency(state.result.silverValue);
  }

  static String? _cropValue(ZakatReady state) {
    final kg = state.entries.cropKg;
    if (kg <= 0) return null;
    final kgText = '${ZakatNumberFormatter.kg(kg)} ${AppStrings.zakatKg}';
    if (state.entries.cropPricePerKg <= 0) return kgText;
    return '$kgText · ${ZakatNumberFormatter.withCurrency(state.result.cropDueMoney)}';
  }
}
