import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/message_card.dart';

class QiblaCompassContent extends StatelessWidget {
  const QiblaCompassContent({
    required this.state,
    super.key,
  });

  final QiblaCompass state;

  @override
  Widget build(BuildContext context) {
    final qibla = state.entity;

    return Column(
      children: [
        // Message card
        Padding(
          padding: AppSize.shp,
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
              ),
              child: SizedBox(
                width: double.infinity,
                child: QiblaMessageCard(
                  title: state.guidanceTitle,
                  subtitle: state.guidanceSubtitle,
                  tone: state.guidanceTone,
                  remainingDegrees: qibla.phoneHeading == null
                      ? null
                      : qibla.remainingDegrees,
                ),
              ),
            ),
          ),
        ),

        AppGap.h(AppSize.p24),

        // Compass dial: the sliver already gives this column a tight height,
        // so the flexible slot only centres the fixed-size dial under the card
        // (it does not size the compass).
        Expanded(
          child: QiblaCompassDial(
            direction: qibla.direction,
            phoneHeading: qibla.phoneHeading,
            isFacing: qibla.isFacing,
          ),
        ),
      ],
    );
  }
}
