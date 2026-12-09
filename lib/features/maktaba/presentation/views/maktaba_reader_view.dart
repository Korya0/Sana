import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_scaffold.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_search_field.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_settings.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_actions.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_body.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_document_apply.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_document_build.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_document_sync.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_lifecycle.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';

class MaktabaReaderView extends StatelessWidget {
  const MaktabaReaderView({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaReaderCubit>(
    create: (_) {
      final cubit = sl<MaktabaReaderCubit>();
      unawaited(cubit.load(bookId));
      return cubit;
    },
    child: const MaktabaReaderContent(),
  );
}

class MaktabaReaderContent extends StatefulWidget {
  const MaktabaReaderContent({super.key});

  @override
  State<MaktabaReaderContent> createState() => MaktabaReaderContentState();
}

class MaktabaReaderContentState extends State<MaktabaReaderContent>
    with
        WidgetsBindingObserver,
        MaktabaReaderStateFields,
        MaktabaReaderSettingsMixin<MaktabaReaderContent>,
        MaktabaReaderDocumentSyncMixin,
        MaktabaReaderDocumentApplyMixin,
        MaktabaReaderDocumentBuildMixin,
        MaktabaReaderBodyMixin,
        MaktabaReaderActionsMixin,
        MaktabaReaderLifecycleMixin {
  @override
  Widget build(BuildContext context) {
    final palette = MaktabaReaderPalette.of(context);
    return BlocBuilder<MaktabaReaderCubit, MaktabaReaderState>(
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
          title: titleOf(state),
          onPop: savePosition,
          onBack: () {
            savePosition();
            context.pop();
          },
          actions: buildActions(context, state, resolvedSettings, palette),
          header: searching && state is MaktabaReaderOpenitiLoaded
              ? MaktabaReaderSearchField(
                  onClose: toggleSearch,
                  onChanged: context.read<MaktabaReaderCubit>().search,
                )
              : null,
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
