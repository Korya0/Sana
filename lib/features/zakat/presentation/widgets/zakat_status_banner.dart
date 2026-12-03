import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_status_tone.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';

class ZakatStatusBanner extends StatelessWidget {
  const ZakatStatusBanner({required this.status, super.key});

  final ZakatStatus status;

  @override
  Widget build(BuildContext context) {
    if (status.message.isEmpty) return const SizedBox.shrink();
    final colors = context.color;
    final (Color fg, Color bg, Color border) = switch (status.tone) {
      ZakatStatusTone.success => (
        colors.textBrand,
        colors.surfaceBrandSecondary,
        colors.borderBrand.withValues(alpha: 0.3),
      ),
      ZakatStatusTone.warning => (
        colors.errorText,
        colors.errorText.withValues(alpha: 0.08),
        colors.errorText.withValues(alpha: 0.2),
      ),
      ZakatStatusTone.normal => (
        colors.textSecondary,
        colors.surfaceSelected,
        colors.dividerColor,
      ),
    };
    final icon = status.tone == ZakatStatusTone.success
        ? AppIcons.checkCircle
        : AppIcons.info;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSize.p12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSize.r12),
        border: Border.all(color: border, width: AppSize.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSize.icon20, color: fg),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              status.message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W500Secondary(
                context,
              ).copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
