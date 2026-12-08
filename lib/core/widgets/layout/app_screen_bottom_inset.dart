import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppScreenBottomInset extends StatelessWidget {
  const AppScreenBottomInset({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: AppGap.h(height ?? AppSize.sbp),
  );
}
