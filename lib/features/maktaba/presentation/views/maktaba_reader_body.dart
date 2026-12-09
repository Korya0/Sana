import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_document_apply.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_document_build.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_reader_loaded_body.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_reader_loading_body.dart';

mixin MaktabaReaderBodyMixin
    on
        State<MaktabaReaderContent>,
        MaktabaReaderStateFields,
        MaktabaReaderDocumentBuildMixin,
        MaktabaReaderDocumentApplyMixin {
  Widget buildBody(
    BuildContext context,
    MaktabaReaderState state,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
    MaktabaReaderMode mode,
  ) {
    switch (state) {
      case MaktabaReaderError(:final message):
        return Center(
          child: SingleChildScrollView(
            child: AppErrorView(
              message: message,
              onRetry: () =>
                  unawaited(context.read<MaktabaReaderCubit>().retry()),
              isEmbedded: true,
            ),
          ),
        );
      case MaktabaReaderInitial():
        return const SizedBox.shrink();
      case MaktabaReaderLoading():
        return MaktabaReaderLoadingBody(
          palette: palette,
          title: titleOf(state),
          mode: mode,
        );
      case MaktabaReaderOpenitiLoaded(:final passages):
      case MaktabaReaderHadithLoaded(:final passages):
        if (passages.isEmpty) {
          return Center(
            child: AppStateView(
              icon: AppIcons.empty,
              title: state is MaktabaReaderOpenitiLoaded
                  ? AppStrings.maktabaReaderEmpty
                  : AppStrings.maktabaNoContent,
              isEmbedded: true,
            ),
          );
        }
        return MaktabaReaderLoadedBody(
          palette: palette,
          typography: typography,
          mode: mode,
          bookTitle: titleOf(state),
          sectionTitle: runningSectionOf(state),
          pageController: pageController,
          scrollController: scrollController,
          documentFor: (pageSize) => documentFor(state, pageSize, typography),
          onApply: (document, pageSize) =>
              applyDocument(document, pageSize, mode),
          onScroll: onScroll,
          onPageChanged: onPageChanged,
        );
    }
  }
}
