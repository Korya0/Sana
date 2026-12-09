import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';

class MaktabaSearchField extends StatelessWidget {
  const MaktabaSearchField({
    required this.controller,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p8,
    ),
    sliver: SliverToBoxAdapter(
      child: AppTextField(
        controller: controller,
        autofocus: true,
        hint: AppStrings.maktabaSearchHint,
        leading: Icon(
          AppIcons.search,
          size: AppSize.icon20,
          color: context.color.iconSecondary,
        ),
        trailing: BlocBuilder<MaktabaSearchCubit, MaktabaSearchState>(
          builder: (context, state) => state is MaktabaSearchInitial
              ? const SizedBox.shrink()
              : AppIconButton(
                  icon: AppIcons.close,
                  tooltip: AppStrings.maktabaClear,
                  onPressed: onClear,
                ),
        ),
        onChanged: context.read<MaktabaSearchCubit>().search,
      ),
    ),
  );
}
