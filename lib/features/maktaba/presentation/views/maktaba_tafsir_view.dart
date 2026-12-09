import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_mode_action.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_scaffold.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_settings.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_body.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_document_build.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_document_sync.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_lifecycle.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_state_fields.dart';

class MaktabaTafsirView extends StatelessWidget {
  const MaktabaTafsirView({required this.slug, required this.surah, super.key});

  final String slug;
  final int surah;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaTafsirCubit>(
    create: (_) {
      final cubit = sl<MaktabaTafsirCubit>();
      unawaited(cubit.load(slug, surah));
      return cubit;
    },
    child: MaktabaTafsirContent(slug: slug, surah: surah),
  );
}

class MaktabaTafsirContent extends StatefulWidget {
  const MaktabaTafsirContent({
    required this.slug,
    required this.surah,
    super.key,
  });

  final String slug;
  final int surah;

  @override
  State<MaktabaTafsirContent> createState() => MaktabaTafsirContentState();
}

class MaktabaTafsirContentState extends State<MaktabaTafsirContent>
    with
        WidgetsBindingObserver,
        MaktabaTafsirStateFields,
        MaktabaReaderSettingsMixin<MaktabaTafsirContent>,
        MaktabaTafsirDocumentSyncMixin,
        MaktabaTafsirDocumentBuildMixin,
        MaktabaTafsirBodyMixin,
        MaktabaTafsirLifecycleMixin {
  @override
  Widget build(BuildContext context) {
    final palette = MaktabaReaderPalette.of(context);
    return BlocBuilder<MaktabaTafsirCubit, MaktabaTafsirState>(
      builder: (context, state) {
        final resolvedSettings = settings ?? const MaktabaSettingsEntity();
        final typography = MaktabaReaderTypography.of(
          context,
          resolvedSettings.readerFontSize,
          palette,
        );
        syncState(state);
        return MaktabaReaderScaffold(
          palette: palette,
          title: title,
          onPop: savePosition,
          onBack: () {
            savePosition();
            context.pop();
          },
          actions: [
            MaktabaReaderModeAction(
              settings: resolvedSettings,
              palette: palette,
              onToggle: () => unawaited(toggleReaderMode(resolvedSettings)),
            ),
          ],
          body: buildBody(
            context,
            state,
            palette,
            typography,
            resolvedSettings.readerMode,
          ),
        );
      },
    );
  }
}
