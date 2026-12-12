import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';

/// Book title and current chapter above the text of a sheet.
class MaktabaRunningHead extends StatelessWidget {
  const MaktabaRunningHead({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    super.key,
  });

  final MaktabaReaderColors palette;
  final String bookTitle;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    final hasSection = sectionTitle.isNotEmpty;
    return Row(
      children: [
        if (hasSection)
          Expanded(
            child: Text(
              sectionTitle,
              maxLines: AppConstants.maxOneLine,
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
        if (hasSection) const SizedBox(width: 12),
        Flexible(
          child: Text(
            bookTitle,
            maxLines: AppConstants.maxOneLine,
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
}
