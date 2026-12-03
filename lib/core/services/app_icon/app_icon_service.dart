import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';

abstract class AppIconService {
  bool get isSupported;

  Future<Result<void>> apply(AppIconVariant variant);
}
