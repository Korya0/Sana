import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_image_cache.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_visual.dart';

/// A drawn book cover: a leather background tinted by the category, a gold
/// double frame and geometric pattern, the category name and icon on top, then
/// the title, a gold hairline and the author and death year near the bottom.
///
/// Nothing is downloaded — the cover is painted, so it works offline and adds
/// no assets. Every text block scales down instead of overflowing when the
/// text scaler grows. After its first paint the cover is rasterized into
/// [MaktabaCoverImageCache], so later appearances composite a cached picture
/// instead of repainting the pattern, shadow and text.
class MaktabaCoverCard extends StatefulWidget {
  const MaktabaCoverCard({
    required this.book,
    required this.onPressed,
    super.key,
  });

  final BookEntity book;
  final VoidCallback onPressed;

  @override
  State<MaktabaCoverCard> createState() => _MaktabaCoverCardState();
}

class _MaktabaCoverCardState extends State<MaktabaCoverCard> {
  final _boundaryKey = GlobalKey();
  String? _captureKey;

  String _cacheKey(BoxConstraints constraints, BuildContext context) =>
      '${widget.book.id}|${constraints.maxWidth.round()}x${constraints.maxHeight.round()}|'
      '${MediaQuery.textScalerOf(context).scale(1)}';

  void _scheduleCapture(String key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final boundaryContext = _boundaryKey.currentContext;
      if (boundaryContext == null) return;
      unawaited(captureMaktabaCoverImage(boundaryContext, key));
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final key = _cacheKey(constraints, context);
      final cached = MaktabaCoverImageCache.get(key);
      if (cached == null && _captureKey != key) {
        _captureKey = key;
        _scheduleCapture(key);
      }
      final subtitle = maktabaBookSubtitle(
        widget.book,
        includeCategory: true,
      );
      return AppPressable(
        onPressed: widget.onPressed,
        semanticLabel: subtitle.isEmpty
            ? widget.book.title
            : '${widget.book.title}، $subtitle',
        excludeChildSemantics: true,
        child: RepaintBoundary(
          key: _boundaryKey,
          child: cached != null
              ? RawImage(
                  image: cached,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  fit: BoxFit.fill,
                )
              : MaktabaCoverVisual(
                  book: widget.book,
                  categoryTitle: maktabaCategoryTitle(
                    widget.book.categoryKey,
                  ),
                  metadata: maktabaCoverMetadata(widget.book),
                ),
        ),
      );
    },
  );
}
