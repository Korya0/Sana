import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Fixed geometry of one paper sheet, shared with the paginator.
class MaktabaPaperMetrics {
  MaktabaPaperMetrics._();

  static const EdgeInsetsDirectional padding = EdgeInsetsDirectional.fromSTEB(
    27,
    22,
    27,
    14,
  );
  static const double runningHeadHeight = 17;
  static const double headGap = 12;
  static const double dividerHeight = 1;
  static const double dividerGap = 16;
  static const double footerGap = 12;
  static const double footerHeight = 15;
  static const double border = 1;

  // Vertical space between two paper sheets in both reader modes.
  static const double pageGap = 14;

  // The sheet size for the space a reader mode gives it.
  static Size paperSize(Size available, MaktabaReaderMode mode) {
    if (mode == MaktabaReaderMode.paged) {
      return Size(
        math.max(1, available.width - 14 - 22),
        math.max(1, available.height - pageGap),
      );
    }
    return Size(
      math.max(1, available.width - 32),
      math.max(1, available.height - pageGap),
    );
  }

  // The area the text can occupy inside the running head and footer.
  static Size bodySize(Size pageSize) {
    final width =
        pageSize.width - padding.horizontal - (border * 2);
    final height =
        pageSize.height -
        padding.vertical -
        runningHeadHeight -
        headGap -
        dividerHeight -
        dividerGap -
        footerGap -
        footerHeight -
        (border * 2);
    return Size(math.max(1, width), math.max(1, height));
  }
}

/// Warm gradient surface behind the paper.
class MaktabaReaderDesk extends StatelessWidget {
  const MaktabaReaderDesk({
    required this.palette,
    required this.child,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.deskTop, palette.deskBottom],
      ),
    ),
    child: child,
  );
}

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

/// One printed page: running head, ornament, body, page number and an optional
/// folded corner in paged mode.
class MaktabaPaperPage extends StatelessWidget {
  const MaktabaPaperPage({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    required this.pageNumber,
    required this.totalPages,
    required this.body,
    super.key,
    this.foldedCorner = false,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;
  final int pageNumber;
  final int totalPages;
  final Widget body;
  final bool foldedCorner;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.paper,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: palette.paperEdge),
      boxShadow: [
        BoxShadow(
          color: palette.paperShadow,
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: palette.paperShadow.withValues(alpha: 0.35),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          // Binding shadow along the spine (right edge in RTL).
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            width: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    palette.spineShadow,
                    palette.spineShadow.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: MaktabaPaperMetrics.padding,
            child: Column(
              children: [
                SizedBox(
                  height: MaktabaPaperMetrics.runningHeadHeight,
                  child: _RunningHead(
                    palette: palette,
                    bookTitle: bookTitle,
                    sectionTitle: sectionTitle,
                  ),
                ),
                const SizedBox(height: MaktabaPaperMetrics.headGap),
                _OrnamentDivider(palette: palette),
                const SizedBox(height: MaktabaPaperMetrics.dividerGap),
                Expanded(
                  child: ClipRect(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: body,
                    ),
                  ),
                ),
                const SizedBox(height: MaktabaPaperMetrics.footerGap),
                SizedBox(
                  height: MaktabaPaperMetrics.footerHeight,
                  child: _PageFooter(
                    palette: palette,
                    pageNumber: pageNumber,
                    totalPages: totalPages,
                  ),
                ),
              ],
            ),
          ),
          if (foldedCorner)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: CustomPaint(
                size: const Size(30, 30),
                painter: _PageCornerPainter(palette),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Renders the measured items of one page with the same spacing the paginator
/// used, so a page never overflows.
class MaktabaReaderPageBody extends StatelessWidget {
  const MaktabaReaderPageBody({
    required this.page,
    required this.typography,
    required this.palette,
    super.key,
  });

  final MaktabaReaderPage page;
  final MaktabaReaderTypography typography;
  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in page.items) ...[
        if (item.leadingGap > 0) SizedBox(height: item.leadingGap),
        _item(item),
      ],
    ],
  );

  Widget _item(MaktabaReaderPageItem item) => switch (item) {
    MaktabaReaderHeadingItem(:final text) => Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: typography.heading,
    ),
    MaktabaReaderTextItem(:final text) => Text(
      text,
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
      style: typography.body,
    ),
    MaktabaReaderHadithItem(:final text, :final number) => _HadithRow(
      text: text,
      number: number,
      typography: typography,
      palette: palette,
    ),
    MaktabaReaderAyahItem(:final text) => Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: typography.ayah,
    ),
    MaktabaReaderNoteItem(:final text, :final indent) => Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        style: typography.note,
      ),
    ),
    MaktabaReaderReferenceItem(:final text) => Text(
      text,
      textAlign: TextAlign.start,
      textDirection: TextDirection.rtl,
      style: typography.reference,
    ),
    MaktabaReaderTafsirMarkerItem() => _TafsirMarker(
      palette: palette,
      typography: typography,
    ),
  };
}

class MaktabaReaderPageSkeleton extends StatelessWidget {
  const MaktabaReaderPageSkeleton({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) => MaktabaPaperPage(
    palette: palette,
    bookTitle: bookTitle,
    sectionTitle: sectionTitle,
    pageNumber: 0,
    totalPages: 0,
    body: const Skeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Bone.multiText(lines: 9),
          SizedBox(height: 18),
          Bone.multiText(lines: 7),
        ],
      ),
    ),
  );
}

class _RunningHead extends StatelessWidget {
  const _RunningHead({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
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

class _OrnamentDivider extends StatelessWidget {
  const _OrnamentDivider({required this.palette});

  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MaktabaPaperMetrics.dividerHeight,
    child: Row(
      children: [
        Expanded(child: _Hairline(palette: palette)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                border: Border.all(
                  color: palette.accent.withValues(alpha: 0.55),
                  width: 0.8,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: _Hairline(palette: palette)),
      ],
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.palette});

  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.7, color: palette.hairline);
}

class _PageFooter extends StatelessWidget {
  const _PageFooter({
    required this.palette,
    required this.pageNumber,
    required this.totalPages,
  });

  final MaktabaReaderPalette palette;
  final int pageNumber;
  final int totalPages;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: _Hairline(palette: palette)),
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
      Expanded(child: _Hairline(palette: palette)),
    ],
  );
}

class _HadithRow extends StatelessWidget {
  const _HadithRow({
    required this.text,
    required this.number,
    required this.typography,
    required this.palette,
  });

  final String text;
  final String? number;
  final MaktabaReaderTypography typography;
  final MaktabaReaderPalette palette;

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

class _TafsirMarker extends StatelessWidget {
  const _TafsirMarker({
    required this.palette,
    required this.typography,
  });

  final MaktabaReaderPalette palette;
  final MaktabaReaderTypography typography;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: 4,
          height: 4,
          color: palette.accent.withValues(alpha: 0.7),
        ),
      ),
      const SizedBox(width: 7),
      Text(
        AppStrings.maktabaTafsirLabel,
        style: TextStyle(
          fontFamily: AppFontsFamily.cairo,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: palette.accent,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: _Hairline(palette: palette)),
    ],
  );
}

class _PageCornerPainter extends CustomPainter {
  const _PageCornerPainter(this.palette);

  final MaktabaReaderPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fold, Paint()..color = palette.fold);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      Paint()
        ..color = palette.foldLine
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _PageCornerPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
