import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

// Guidance tone
enum QiblaGuidanceTone { normal, success, error }

sealed class QiblaState {
  const QiblaState();
}

final class QiblaInitial extends QiblaState {
  const QiblaInitial();
}

final class QiblaPermission extends QiblaState {
  const QiblaPermission();
}

final class QiblaLoading extends QiblaState {
  const QiblaLoading();
}

final class QiblaCompass extends QiblaState {
  const QiblaCompass({
    required this.entity,
    this.heading,
    this.tilt,
    this.isLowAccuracy,
  });

  final QiblaEntity entity;
  final double? heading;
  final double? tilt;
  final bool? isLowAccuracy;

  // Guidance title
  String get guidanceTitle {
    if (entity.isFacing) return AppStrings.qiblaFacing;
    if (entity.isLowAccuracy) return AppStrings.qiblaLowAccuracy;
    if (entity.isNotFlat) return AppStrings.qiblaPlaceFlat;
    return entity.angleDifference > 0
        ? AppStrings.qiblaTurnRight
        : AppStrings.qiblaTurnLeft;
  }

  // Guidance subtitle
  String get guidanceSubtitle {
    if (entity.isFacing) return AppStrings.qiblaHoldInDirection;
    if (entity.isLowAccuracy) return AppStrings.qiblaFlatSurfaceGuidance;
    if (entity.isNotFlat) return AppStrings.qiblaFlatSurfaceGuidance;
    return AppStrings.qiblaTurnGuidance;
  }

  // Guidance tone
  QiblaGuidanceTone get guidanceTone {
    if (entity.isFacing) return QiblaGuidanceTone.success;
    if (entity.isLowAccuracy || entity.isNotFlat) {
      return QiblaGuidanceTone.error;
    }
    return QiblaGuidanceTone.normal;
  }
}

final class QiblaDenied extends QiblaState {
  const QiblaDenied(this.message);

  final String message;
}

final class QiblaFailed extends QiblaState {
  const QiblaFailed(this.message);

  final String message;
}

final class QiblaUnsupported extends QiblaState {
  const QiblaUnsupported(this.message);

  final String message;
}
