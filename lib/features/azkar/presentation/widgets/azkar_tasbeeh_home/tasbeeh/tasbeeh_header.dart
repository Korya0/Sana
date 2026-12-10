import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';

class TasbeehHeader extends StatelessWidget {
  const TasbeehHeader({
    required this.label,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(
        child: AppSectionHeader(title: AppStrings.tasbeehTitle),
      ),
      AppTextButton(label: label, icon: icon, onPressed: onTap),
    ],
  );
}
