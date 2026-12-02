import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_sheet_body.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

class MaktabaSheetScaffold extends StatelessWidget {
  const MaktabaSheetScaffold({
    required this.title,
    required this.onDismiss,
    required this.children,
    super.key,
    this.description,
  });

  final String title;
  final String? description;
  final VoidCallback onDismiss;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Leave room for the header/divider/padding inside the viewport so the
    // sheet body always gets a bounded height and can scroll instead of clip.
    final maxBodyHeight = AppSize.maxSheetBodyHeight(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSize.p16,
            end: AppSize.p16,
            top: AppSize.p8,
          ),
          child: AppSheetHeader(title: title, onDismiss: onDismiss),
        ),
        const AppDivider(),
        if (description != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSize.p16,
              end: AppSize.p16,
              top: AppSize.p12,
            ),
            child: Text(
              description!,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ),
        AppGap.h(AppSize.p8),
        Flexible(
          fit: FlexFit.loose,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSize.p16,
              end: AppSize.p16,
              bottom: AppSize.p16,
            ),
            child: AppSheetBody(maxHeight: maxBodyHeight, children: children),
          ),
        ),
      ],
    );
  }
}
