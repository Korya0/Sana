import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';

class ZakatInfoSection {
  const ZakatInfoSection({required this.body, this.title});

  final String? title;
  final String body;
}

class ZakatInfoContent {
  const ZakatInfoContent({
    required this.title,
    required this.sections,
    this.intro,
  });

  final String title;
  final String? intro;
  final List<ZakatInfoSection> sections;
}

class ZakatInfoContentBuilder {
  const ZakatInfoContentBuilder._();

  static ZakatInfoContent forTopic(ZakatInfoTopic topic) => switch (topic) {
    ZakatInfoTopic.cash => const ZakatInfoContent(
      title: AppStrings.zakatInfoCashTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoCashBody)],
    ),
    ZakatInfoTopic.gold => const ZakatInfoContent(
      title: AppStrings.zakatInfoGoldTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoGoldBody)],
    ),
    ZakatInfoTopic.silver => const ZakatInfoContent(
      title: AppStrings.zakatInfoSilverTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoSilverBody)],
    ),
    ZakatInfoTopic.tradeGoods => const ZakatInfoContent(
      title: AppStrings.zakatInfoTradeTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoTradeBody)],
    ),
    ZakatInfoTopic.debtsOwedToMe => const ZakatInfoContent(
      title: AppStrings.zakatInfoDebtsOwedTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoDebtsOwedBody)],
    ),
    ZakatInfoTopic.debtsIOwe => const ZakatInfoContent(
      title: AppStrings.zakatInfoDebtsIOweTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoDebtsIOweBody)],
    ),
    ZakatInfoTopic.crops => const ZakatInfoContent(
      title: AppStrings.zakatInfoCropsTitle,
      sections: [ZakatInfoSection(body: AppStrings.zakatInfoCropsBody)],
    ),
    ZakatInfoTopic.nisab => const ZakatInfoContent(
      title: AppStrings.zakatNisabSheetTitle,
      intro: AppStrings.zakatNisabSheetGoldSilver,
      sections: [
        ZakatInfoSection(body: AppStrings.zakatNisabSheetViews),
        ZakatInfoSection(body: AppStrings.zakatInfoConsult),
      ],
    ),
    ZakatInfoTopic.calculation => const ZakatInfoContent(
      title: AppStrings.zakatHelpTitle,
      sections: [
        ZakatInfoSection(
          title: AppStrings.zakatHelpWealthTitle,
          body: AppStrings.zakatHelpWealthBody,
        ),
        ZakatInfoSection(
          title: AppStrings.zakatHelpCropsTitle,
          body: AppStrings.zakatHelpCropsBody,
        ),
        ZakatInfoSection(
          title: AppStrings.zakatHelpHawlTitle,
          body: AppStrings.zakatHelpHawlBody,
        ),
        ZakatInfoSection(body: AppStrings.zakatHelpRoundingBody),
        ZakatInfoSection(body: AppStrings.zakatInfoConsult),
      ],
    ),
  };
}
