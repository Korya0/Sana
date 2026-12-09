import 'package:flutter/material.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaRunningHead extends StatelessWidget {
  const MaktabaRunningHead({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (sectionTitle.isNotEmpty)
        Expanded(
          child: Text(
            sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppFontsFamily.cairo,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.3,
              letterSpacing: 0.1,
              color: palette.accent,
            ),
          ),
        )
      else
        const Spacer(),
      if (sectionTitle.isNotEmpty) const SizedBox(width: 12),
      Flexible(
        child: Text(
          bookTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontFamily: AppFontsFamily.cairo,
            fontSize: 10.5,
            height: 1.3,
            letterSpacing: 0.2,
            color: palette.inkSoft,
          ),
        ),
      ),
    ],
  );
}
