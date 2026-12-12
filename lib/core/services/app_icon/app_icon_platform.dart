import 'package:sana/core/services/app_icon/app_icon_service.dart';

abstract interface class AppIconPlatform {
  bool get isSupported;

  Future<void> setVariant(AppIconVariant variant);
}
