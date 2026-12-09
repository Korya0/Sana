import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';

// Confirms and clears the downloaded texts
Future<void> clearMaktabaCache(BuildContext context) async {
  final confirmed = await CustomConfirmationDialog.show(
    context: context,
    title: AppStrings.maktabaClearCacheTitle,
    message: AppStrings.maktabaClearCacheMessage,
    confirmText: AppStrings.maktabaClear,
    cancelText: AppStrings.cancel,
  );
  if (confirmed != true || !context.mounted) return;

  final success = await context.read<MaktabaSettingsCubit>().clearCache();
  if (!context.mounted) return;
  AppToast.show(
    context,
    success
        ? AppStrings.maktabaCacheCleared
        : AppStrings.maktabaClearCacheError,
    type: success ? AppToastType.success : AppToastType.error,
  );
}

// Persists the reader font size and reports failure
Future<void> saveMaktabaFontSize(BuildContext context, double value) async {
  final success = await context.read<MaktabaSettingsCubit>().setReaderFontSize(
    value,
  );
  if (!context.mounted || success) return;
  AppToast.show(
    context,
    AppStrings.maktabaSettingsSaveError,
    type: AppToastType.error,
  );
}
