import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_help_preview_widgets.dart';

class QuranTasmeeIllustration extends StatefulWidget {
  const QuranTasmeeIllustration({super.key});

  @override
  State<QuranTasmeeIllustration> createState() =>
      _QuranTasmeeIllustrationState();
}

class _QuranTasmeeIllustrationState extends State<QuranTasmeeIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.s4);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.shouldReduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final isTasmeeActive = reduceMotion || (t >= 0.28 && t <= 0.88);
        final showTap = !reduceMotion && t >= 0.14 && t <= 0.34;
        final tapScale = t < 0.24
            ? AppConstants.qiblaCheckmarkStartScale
            : AppConstants.scaleNormal;
        final wordOpacity = reduceMotion
            ? AppConstants.opacityTransparent
            : _wordOpacity(t);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pixel-accurate Quran top bar with Tasmee toggle
              QuranHelpTopBarPreview(
                isTasmeeActive: isTasmeeActive,
                showTasmeeTap: showTap,
                tapScale: tapScale,
              ),
              AppGap.h(AppSize.p24),

              // Same two ayahs: words hide completely while ayah symbols remain
              Text.rich(
                TextSpan(
                  children: [
                    buildQuranHelpAyahSpan(
                      context,
                      text: AppStrings.quranHelpSampleAyahOne,
                      arabicNumber: '١',
                      wordOpacity: wordOpacity,
                    ),
                    const TextSpan(text: '  '),
                    buildQuranHelpAyahSpan(
                      context,
                      text: AppStrings.quranHelpSampleAyahTwo,
                      arabicNumber: '٢',
                      wordOpacity: wordOpacity,
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  double _wordOpacity(double t) {
    if (t < 0.28) return AppConstants.opacityFull;
    if (t < 0.42) {
      final progress = (t - 0.28) / 0.14;
      return AppConstants.opacityFull - progress;
    }
    if (t < 0.78) return AppConstants.opacityTransparent;
    if (t < 0.9) {
      return (t - 0.78) / 0.12;
    }
    return AppConstants.opacityFull;
  }
}
