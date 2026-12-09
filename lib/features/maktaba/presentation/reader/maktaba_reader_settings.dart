import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';

mixin MaktabaReaderSettingsMixin<T extends StatefulWidget> on State<T> {
  MaktabaSettingsEntity? get settings;
  set settings(MaktabaSettingsEntity? value);

  // Reader settings load once; failures keep the defaults.
  Future<void> loadReaderSettings() async {
    final result = await sl<GetMaktabaSettingsUseCase>()();
    if (!mounted) return;
    if (result case Success(data: final loaded)) {
      setState(() => settings = loaded);
    }
  }

  Future<void> toggleReaderMode(MaktabaSettingsEntity current) async {
    final next = current.copyWith(readerMode: current.readerMode.toggled);
    setState(() => settings = next);
    await sl<UpdateMaktabaSettingsUseCase>()(next);
  }
}
