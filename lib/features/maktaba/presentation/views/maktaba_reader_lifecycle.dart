import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_settings.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

mixin MaktabaReaderLifecycleMixin
    on
        State<MaktabaReaderContent>,
        WidgetsBindingObserver,
        MaktabaReaderStateFields,
        MaktabaReaderSettingsMixin<MaktabaReaderContent> {
  // Implemented by the document sync mixin.
  void savePosition();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(loadReaderSettings());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cubit ??= context.read<MaktabaReaderCubit>();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Keep the position when the app goes to the background; the system may
    // kill it before the page gets a chance to dispose.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      savePosition();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    savePosition();
    pageController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
