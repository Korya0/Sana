import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_mode_action.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_settings.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_reader_sheets.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

mixin MaktabaReaderActionsMixin
    on
        State<MaktabaReaderContent>,
        MaktabaReaderStateFields,
        MaktabaReaderSettingsMixin<MaktabaReaderContent> {
  void toggleSearch() {
    setState(() => searching = !searching);
    if (!searching) {
      context.read<MaktabaReaderCubit>().clearSearch();
    }
  }

  List<Widget> buildActions(
    BuildContext context,
    MaktabaReaderState state,
    MaktabaSettingsEntity settings,
    MaktabaReaderPalette palette,
  ) {
    final book = bookOf(state);
    final isOpeniti = state is MaktabaReaderOpenitiLoaded;
    return [
      if (state is MaktabaReaderOpenitiLoaded ||
          state is MaktabaReaderHadithLoaded)
        MaktabaReaderModeAction(
          settings: settings,
          palette: palette,
          onToggle: () => unawaited(toggleReaderMode(settings)),
        ),
      if (isOpeniti)
        AppIconButton(
          icon: searching ? AppIcons.close : AppIcons.search,
          tooltip: searching
              ? AppStrings.maktabaCloseSearch
              : AppStrings.maktabaReaderSearch,
          color: palette.ink,
          onPressed: toggleSearch,
        ),
      if (hasSections(state))
        AppIconButton(
          icon: AppIcons.maktabaSection,
          tooltip: AppStrings.maktabaSectionsSheetTitle,
          color: palette.ink,
          onPressed: () => unawaited(openMaktabaReaderSections(context, state)),
        ),
      if (book != null)
        AppIconButton(
          icon: AppIcons.info,
          tooltip: AppStrings.maktabaInfo,
          color: palette.ink,
          onPressed: () => unawaited(openMaktabaBookInfo(context, book)),
        ),
    ];
  }
}
