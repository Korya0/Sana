import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_info_content_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatInfoSheet extends StatelessWidget {
  const ZakatInfoSheet({required this.topic, super.key});

  final ZakatInfoTopic topic;

  @override
  Widget build(BuildContext context) {
    final content = ZakatInfoContentBuilder.forTopic(topic);
    return ZakatSheetScaffold(
      title: content.title,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (content.intro != null) ...[
              Text(
                content.intro!,
                style: AppTextStyles.font14W500Secondary(context),
              ),
              AppGap.h(AppSize.p16),
            ],
            for (var i = 0; i < content.sections.length; i++) ...[
              if (content.sections[i].title != null) ...[
                Text(
                  content.sections[i].title!,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                AppGap.h(AppSize.p8),
              ],
              Text(
                content.sections[i].body,
                style: AppTextStyles.font14W500Secondary(context),
              ),
              if (i < content.sections.length - 1) AppGap.h(AppSize.p16),
            ],
          ],
        ),
      ],
    );
  }
}
