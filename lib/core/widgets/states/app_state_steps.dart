import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';

class AppStateSteps extends StatelessWidget {
  const AppStateSteps({required this.steps, super.key, this.animations});

  final List<String> steps;
  final List<Animation<double>>? animations;

  // The one place step numbers are formatted: every badge goes through
  // here so a future locale-aware numbering change has a single home.
  static String _stepNumberLabel(int index) => '${index + 1}';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < steps.length; i++)
        AppStateReveal(
          animation: animations?[i] ?? kAlwaysCompleteAnimation,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: i == steps.length - 1 ? 0 : AppSize.p12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number badge
                Container(
                  width: AppSize.w24,
                  height: AppSize.h24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.color.iconBrand,
                      width: AppSize.badgeBorderWidth,
                    ),
                  ),
                  child: Text(
                    _stepNumberLabel(i),
                    style: AppTextStyles.font12W700Brand(context),
                  ),
                ),
                AppGap.w(AppSize.p12),

                // Step text
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: AppSize.p2),
                    child: Text(
                      steps[i],
                      style: AppTextStyles.font14W500Secondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
