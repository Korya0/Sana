import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';

// Opens the library settings, then refreshes the home on return.
Future<void> openMaktabaSettings(BuildContext context) async {
  await context.push(AppRoutes.maktabaSettingsView);
  if (!context.mounted) return;
  await context.read<MaktabaHomeCubit>().load();
}

// Removes the total-books card for good and reports a failed save
Future<void> hideMaktabaTotalCard(BuildContext context) async {
  final hidden = await context.read<MaktabaHomeCubit>().hideTotalCard();
  if (!context.mounted || hidden) return;
  AppToast.show(
    context,
    AppStrings.maktabaSettingsSaveError,
    type: AppToastType.error,
  );
}

class MaktabaHomeActions extends StatelessWidget {
  const MaktabaHomeActions({required this.onSettingsPressed, super.key});

  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIconButton(
        icon: AppIcons.search,
        tooltip: AppStrings.maktabaSearch,
        onPressed: () => context.push(AppRoutes.maktabaSearchView),
      ),
      AppIconButton(
        icon: AppIcons.settings,
        tooltip: AppStrings.maktabaSettings,
        onPressed: onSettingsPressed,
      ),
    ],
  );
}
