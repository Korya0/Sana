import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_info_content_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatHelpSheet extends StatelessWidget {
  const ZakatHelpSheet({super.key});

  static const List<ZakatInfoTopic> _topics = [
    ZakatInfoTopic.nisab,
    ZakatInfoTopic.cash,
    ZakatInfoTopic.gold,
    ZakatInfoTopic.silver,
    ZakatInfoTopic.tradeGoods,
    ZakatInfoTopic.debtsOwedToMe,
    ZakatInfoTopic.debtsIOwe,
    ZakatInfoTopic.crops,
    ZakatInfoTopic.calculation,
  ];

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < _topics.length; i++) {
      final content = ZakatInfoContentBuilder.forTopic(_topics[i]);
      children.add(
        _TopicSection(
          content: content,
          showTitle: content.title != AppStrings.zakatHelpTitle,
        ),
      );
      if (i < _topics.length - 1) {
        children.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSize.p16),
            child: const AppDivider(),
          ),
        );
      }
    }

    return ZakatSheetScaffold(
      title: AppStrings.zakatHelpTitle,
      showDoneAction: false,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ],
    );
  }
}

class _TopicSection extends StatelessWidget {
  const _TopicSection({required this.content, this.showTitle = true});

  final ZakatInfoContent content;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle)
          Text(
            content.title,
            style: AppTextStyles.font16W700Primary(context),
          ),
        if (content.intro != null) ...[
          AppGap.h(AppSize.p8),
          Text(
            content.intro!,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ],
        AppGap.h(AppSize.p12),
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
          if (i < content.sections.length - 1) AppGap.h(AppSize.p12),
        ],
      ],
    );
  }
}