import 'package:flutter/material.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';

class AppPrimaryButton extends StatelessWidget {
  // Creates button
  const AppPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isExpanded = false,
    this.isCompact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isExpanded;
  final bool isCompact;

  // Builds button
  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    isExpanded: isExpanded,
    isCompact: isCompact,
  );
}
