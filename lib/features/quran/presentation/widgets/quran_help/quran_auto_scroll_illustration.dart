import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_help_preview_widgets.dart';

class QuranAutoScrollIllustration extends StatefulWidget {
  const QuranAutoScrollIllustration({super.key});

  @override
  State<QuranAutoScrollIllustration> createState() =>
      _QuranAutoScrollIllustrationState();
}

class _QuranAutoScrollIllustrationState
    extends State<QuranAutoScrollIllustration>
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

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final isAutoScrollActive = reduceMotion || t >= 0.25;
          final showTap = !reduceMotion && t >= 0.1 && t <= 0.3;
          final tapScale = t < 0.2
              ? AppConstants.qiblaCheckmarkStartScale
              : AppConstants.scaleNormal;
          final scrollProgress = reduceMotion
              ? 0.0
              : ((t - 0.25) / 0.75).clamp(0.0, 1.0);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pixel-accurate Quran top bar with Auto-Scroll toggle
              QuranHelpTopBarPreview(
                isAutoScrollActive: isAutoScrollActive,
                showAutoScrollTap: showTap,
                tapScale: tapScale,
              ),
              AppGap.h(AppSize.p12),

              // Scrolling stacked ayahs viewport
              SizedBox(
                height: AppSize.h88,
                width: double.infinity,
                child: ClipRect(
                  child: OverflowBox(
                    minHeight: 0,
                    maxHeight: double.infinity,
                    alignment: Alignment.topCenter,
                    child: FractionalTranslation(
                      translation: Offset(0, -scrollProgress * 0.42),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: const _StackedAyahsList(),
      ),
    );
  }
}

class _StackedAyahsList extends StatelessWidget {
  const _StackedAyahsList();

  static const _ayahs = [
    (AppStrings.quranHelpSampleAyahOne, '١'),
    (AppStrings.quranHelpSampleAyahTwo, '٢'),
    (AppStrings.quranHelpSampleAyahThree, '٣'),
    (AppStrings.quranHelpSampleAyahFour, '٤'),
    (AppStrings.quranHelpSampleAyahOne, '١'),
    (AppStrings.quranHelpSampleAyahTwo, '٢'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < _ayahs.length; i++) ...[
        Text.rich(
          buildQuranHelpAyahSpan(
            context,
            text: _ayahs[i].$1,
            arabicNumber: _ayahs[i].$2,
          ),
          textAlign: TextAlign.center,
        ),
        if (i < _ayahs.length - 1) AppGap.h(AppSize.p4),
      ],
    ],
  );
}
