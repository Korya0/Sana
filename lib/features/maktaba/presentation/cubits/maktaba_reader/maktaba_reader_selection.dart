import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderSelectionMixin on Cubit<MaktabaReaderState> {
  set section(String? value);
  set query(String value);

  // Implemented by the other mixins.
  void emitOpeniti({double restoreOffset = 0});
  Future<void> savePosition(double offset);

  // Selects a chapter, or null for the whole book
  void selectSection(String? newSection) {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    section = newSection;
    emitOpeniti();
    unawaited(savePosition(0));
  }

  // Searches inside the book
  void search(String newQuery) {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    query = newQuery;
    emitOpeniti();
  }

  // Clears the in-book search
  void clearSearch() {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    query = '';
    emitOpeniti();
  }
}
