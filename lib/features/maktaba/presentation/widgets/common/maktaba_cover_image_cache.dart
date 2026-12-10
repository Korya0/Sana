import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

/// Bounded cache of covers rasterized once, so scrolling a grid only
/// composites cached pictures after a cover's first paint.
class MaktabaCoverImageCache {
  MaktabaCoverImageCache._();

  static const int _maxEntries = 40;
  static final Map<String, ui.Image> _images = <String, ui.Image>{};

  static ui.Image? get(String key) {
    final image = _images.remove(key);
    if (image == null) return null;
    _images[key] = image;
    return image;
  }

  static void clear() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  static void put(String key, ui.Image image) {
    final replaced = _images.remove(key);
    replaced?.dispose();
    while (_images.length >= _maxEntries) {
      final oldest = _images.keys.first;
      _images.remove(oldest)?.dispose();
    }
    _images[key] = image;
  }
}

// Captures the cover painted under [context] into the cache under [key].
Future<void> captureMaktabaCoverImage(BuildContext context, String key) async {
  final render = context.findRenderObject();
  if (render is! RenderRepaintBoundary) return;
  try {
    final image = await render.toImage(
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    MaktabaCoverImageCache.put(key, image);
  } on Object {
    return;
  }
}
