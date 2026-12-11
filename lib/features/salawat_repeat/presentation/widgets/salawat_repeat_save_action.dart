import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';

class SalawatRepeatSaveAction extends StatelessWidget {
  const SalawatRepeatSaveAction({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SalawatRepeatCubit, SalawatRepeatState>(
        buildWhen: (previous, current) =>
            current is SalawatRepeatReady &&
            (previous is! SalawatRepeatReady ||
                previous.canSave != current.canSave),
        builder: (context, state) {
          final canSave = state is SalawatRepeatReady && state.canSave;
          return AppTextButton(
            label: AppStrings.save,
            textStyle: canSave
                ? AppTextStyles.font14W700Brand(context)
                : AppTextStyles.font14W700Secondary(context),
            onPressed: canSave
                ? () => unawaited(context.read<SalawatRepeatCubit>().save())
                : null,
          );
        },
      );
}
