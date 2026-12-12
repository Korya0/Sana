import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hairline.dart';

/// Page number out of the total, between two hairlines.
class MaktabaPageFooter extends StatelessWidget {
  const MaktabaPageFooter({
    required this.palette,
    required this.pageNumber,
    required this.totalPages,
    super.key,
  });

  final MaktabaReaderColors palette;
  final int pageNumber;
  final int totalPages;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: MaktabaHairline(palette: palette)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$pageNumber',
              style: TextStyle(
                fontFamily: AppFontsFamily.cairo,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                height: 1,
                color: palette.ink,
              ),
            ),
            Text(
              '  /  $totalPages',
              style: TextStyle(
                fontFamily: AppFontsFamily.cairo,
                fontSize: 10,
                height: 1,
                color: palette.inkSoft,
              ),
            ),
          ],
        ),
      ),
      Expanded(child: MaktabaHairline(palette: palette)),
    ],
  );
}
