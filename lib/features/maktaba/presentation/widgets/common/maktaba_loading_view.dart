import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';

class MaktabaLoadingView extends StatelessWidget {
  const MaktabaLoadingView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(AppSize.p24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress
          SizedBox(
            width: AppSize.icon32,
            height: AppSize.icon32,
            child: CircularProgressIndicator(
              strokeWidth: AppSize.progressStrokeWidth,
            ),
          ),
          AppGap.h(AppSize.p16),

          // Explanation
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ],
      ),
    ),
  );
}
