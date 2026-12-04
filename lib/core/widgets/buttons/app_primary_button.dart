import 'package:flutter/material.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';

class AppPrimaryButton extends StatelessWidget {
  // Creates button
  const AppPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;
  final bool compact;

  // Builds button
  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    expand: expand,
    compact: compact,
  );
}
