import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

/// A compact reader app bar that sits on the desk instead of a Material
/// surface, so the paper keeps the stage.
class MaktabaReaderTopBar extends StatelessWidget {
  const MaktabaReaderTopBar({
    required this.title,
    required this.palette,
    super.key,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final MaktabaReaderPalette palette;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Row(
      children: [
        const SizedBox(width: 4),
        AppIconButton(
          icon: AppIcons.back,
          tooltip: AppStrings.back,
          color: palette.ink,
          size: 19,
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFontsFamily.cairo,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: palette.ink,
            ),
          ),
        ),
        ...actions,
        const SizedBox(width: 4),
      ],
    ),
  );
}
