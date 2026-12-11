import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';

class OpenCustomAzkarForm {
  const OpenCustomAzkarForm._();

  static Future<void> andReload(
    BuildContext context, {
    String? categoryId,
    required Future<void> Function() reload,
  }) async {
    final saved = await context.pushNamed<CustomCategoryEntity>(
      AppRoutes.customAzkarFormView,
      queryParameters: categoryId == null
          ? const {}
          : {AppRoutes.customAzkarFormCategoryIdParam: categoryId},
    );
    if (saved == null || !context.mounted) return;
    await reload();
  }
}
