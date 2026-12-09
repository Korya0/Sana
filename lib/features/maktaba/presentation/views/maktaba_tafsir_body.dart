import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_document_build.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_document_sync.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_tafsir_loaded_body.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_tafsir_loading_body.dart';

mixin MaktabaTafsirBodyMixin
    on
        State<MaktabaTafsirContent>,
        MaktabaTafsirStateFields,
        MaktabaTafsirDocumentSyncMixin,
        MaktabaTafsirDocumentBuildMixin {
  Widget buildBody(
    BuildContext context,
    MaktabaTafsirState state,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
    MaktabaReaderMode mode,
  ) {
    switch (state) {
      case MaktabaTafsirError(:final message):
        return Center(
          child: SingleChildScrollView(
            child: AppErrorView(
              message: message,
              onRetry: () =>
                  unawaited(context.read<MaktabaTafsirCubit>().retry()),
              isEmbedded: true,
            ),
          ),
        );
      case MaktabaTafsirInitial():
        return const SizedBox.shrink();
      case MaktabaTafsirLoading():
        return MaktabaTafsirLoadingBody(
          palette: palette,
          title: title,
          sourceTitle: sourceTitle,
          mode: mode,
        );
      case MaktabaTafsirLoaded(:final ayahs):
        if (ayahs.isEmpty) {
          return const Center(
            child: AppStateView(
              icon: AppIcons.empty,
              title: AppStrings.maktabaNoContent,
              isEmbedded: true,
            ),
          );
        }
        return MaktabaTafsirLoadedBody(
          palette: palette,
          typography: typography,
          mode: mode,
          bookTitle: title,
          sectionTitle: sourceTitle,
          pageController: pageController,
          scrollController: scrollController,
          documentFor: (pageSize) =>
              documentFor(state, ayahs, pageSize, typography),
          onApply: (document, pageSize) =>
              applyDocument(document, pageSize, mode),
          onScroll: onScroll,
          onPageChanged: onPageChanged,
        );
    }
  }
}
