import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_cache_card.dart';

class MaktabaSettingsDownloadedSection extends StatelessWidget {
  const MaktabaSettingsDownloadedSection({
    required this.cacheMegabytes,
    required this.isBusy,
    required this.onClear,
    super.key,
  });

  final double cacheMegabytes;
  final bool isBusy;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p8,
        ),
        sliver: const SliverToBoxAdapter(
          child: AppSectionHeader(title: AppStrings.maktabaDownloadedTitle),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(
          child: MaktabaCacheCard(
            megabytes: cacheMegabytes,
            isBusy: isBusy,
            onClear: onClear,
          ),
        ),
      ),
    ],
  );
}
