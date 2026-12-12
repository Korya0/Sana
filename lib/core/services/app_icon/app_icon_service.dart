import 'package:sana/core/error/result.dart';

enum AppIconVariant { light, dark }

abstract interface class AppIconService {
  bool get isSupported;

  Future<Result<void>> apply(AppIconVariant variant);
}
