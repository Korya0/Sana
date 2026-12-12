import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_typography.dart';

/// A hadith with its number in a small circle, if it has one.
class MaktabaHadithRow extends StatelessWidget {
  const MaktabaHadithRow({
    required this.text,
    required this.number,
    required this.typography,
    required this.palette,
    super.key,
  });

  final String text;
  final String? number;
  final MaktabaReaderTypography typography;
  final MaktabaReaderColors palette;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 25,
        height: 25,
        child: number == null
            ? null
            : Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  number!,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: AppFontsFamily.cairo,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: palette.accent,
                  ),
                ),
              ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          style: typography.hadith,
        ),
      ),
    ],
  );
}
