import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_document_cache.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';

mixin MaktabaTafsirStateFields on State<MaktabaTafsirContent> {
  MaktabaTafsirCubit? cubit;

  // Reader settings load once; failures keep the defaults.
  MaktabaSettingsEntity? settings;

  // Position is stored as an absolute character offset so it survives a font
  // size or page size change. It maps back to a page through the paginator.
  double currentOffset = 0;
  double? pendingJumpOffset;
  bool restored = false;

  final PageController pageController = PageController();
  final ScrollController scrollController = ScrollController();

  MaktabaReaderDocument? appliedDocument;
  Size? appliedPageSize;
  MaktabaReaderMode? appliedMode;
  final MaktabaReaderDocumentCache documentCache = MaktabaReaderDocumentCache();

  String get surahName =>
      widget.surah >= 1 && widget.surah <= maktabaSurahNames.length
      ? maktabaSurahNames[widget.surah - 1]
      : '';

  String get title => surahName.isEmpty
      ? maktabaTafsirTitle(widget.slug)
      : AppStrings.maktabaSurahTitle(surahName);

  String get sourceTitle => maktabaTafsirTitle(widget.slug);
}
