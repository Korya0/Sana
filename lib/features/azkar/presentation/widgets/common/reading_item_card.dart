import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_badge.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_action_chip.dart';

class ReadingItemCard extends StatelessWidget {
  const ReadingItemCard({
    required this.text,
    required this.fontSize,
    super.key,
    this.virtue,
    this.showBadge = false,
    this.onCopyTap,
    this.leadingActions,
  });

  final String text;
  final double fontSize;
  final String? virtue;
  final bool showBadge;
  final VoidCallback? onCopyTap;
  final Widget? leadingActions;

  @override
  Widget build(BuildContext context) {
    final trimmedVirtue = virtue?.trim();
    final maxTextWidth =
        (MediaQuery.sizeOf(context).width -
                AppSize.shp.horizontal -
                AppSize.p16 * AppConstants.boxBorderSides -
                AppSize.p8 * AppConstants.boxBorderSides)
            .clamp(0.0, double.infinity)
            .toDouble();

    return RepaintBoundary(
      child: AppSectionCard(
        padding: EdgeInsets.all(AppSize.p16),
        child: Stack(
          children: [
            PositionedDirectional(
              top: AppSize.p8,
              start: AppSize.p8,
              child: ZikrActionChip(
                icon: AppIcons.copy,
                label: AppStrings.copyZikrText,
                onPressed: onCopyTap,
              ),
            ),
            if (leadingActions != null)
              PositionedDirectional(
                top: AppSize.p4,
                end: AppSize.p4,
                child: leadingActions!,
              )
            else if (showBadge)
              PositionedDirectional(
                top: AppSize.p8,
                end: AppSize.p8,
                child: const ZikrBadge(),
              ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  top: AppSize.p64,
                  start: AppSize.p8,
                  end: AppSize.p8,
                  bottom: AppSize.p8,
                ),
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxTextWidth),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  text,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.fontZikrW700Primary(
                                    context,
                                    fontSize,
                                  ),
                                ),
                                if (trimmedVirtue != null &&
                                    trimmedVirtue.isNotEmpty) ...[
                                  AppGap.h(AppSize.p24),
                                  const AppDivider(),
                                  AppGap.h(AppSize.p12),
                                  Text(
                                    AppStrings.zikrVirtue,
                                    textAlign: TextAlign.start,
                                    style: AppTextStyles.font14W700Brand(
                                      context,
                                    ),
                                  ),
                                  AppGap.h(AppSize.p4),
                                  Text(
                                    trimmedVirtue,
                                    textAlign: TextAlign.start,
                                    style: AppTextStyles.font14W500Secondary(
                                      context,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
