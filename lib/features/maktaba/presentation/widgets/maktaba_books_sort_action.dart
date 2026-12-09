import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sort_sheet.dart';

// Shows the sort sheet and applies the chosen sort, when the list is loaded.
Future<void> openMaktabaBooksSort(BuildContext context) async {
  final cubit = context.read<MaktabaBooksCubit>();
  final state = cubit.state;
  if (state is! MaktabaBooksLoaded) return;

  final sort = await AppBottomSheet.show<MaktabaBookSort>(
    context: context,
    child: MaktabaSortSheet(selected: state.sort),
  );
  if (sort != null) cubit.setSort(sort);
}

class MaktabaBooksSortAction extends StatelessWidget {
  const MaktabaBooksSortAction({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MaktabaBooksCubit, MaktabaBooksState>(
        builder: (context, state) => AppIconButton(
          icon: AppIcons.maktabaSort,
          tooltip: AppStrings.maktabaSort,
          onPressed: state is MaktabaBooksLoaded
              ? () => unawaited(openMaktabaBooksSort(context))
              : null,
        ),
      );
}
