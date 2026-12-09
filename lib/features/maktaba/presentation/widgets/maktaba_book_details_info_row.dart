import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

// One info line
class MaktabaBookDetailsInfoRow extends StatelessWidget {
  const MaktabaBookDetailsInfoRow({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: AppSize.p4),
    child: Text(text, style: AppTextStyles.font14W500Primary(context)),
  );
}
