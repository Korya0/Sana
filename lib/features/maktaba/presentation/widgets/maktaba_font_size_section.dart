import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_font_size_preview.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_font_size_slider.dart';

// Slider over the reader font bounds: the preview follows the thumb live and
// the value is saved once, when the drag ends.
class MaktabaFontSizeSection extends StatefulWidget {
  const MaktabaFontSizeSection({
    required this.fontSize,
    required this.isEnabled,
    required this.onChangeEnd,
    super.key,
  });

  final double fontSize;
  final bool isEnabled;
  final ValueChanged<double> onChangeEnd;

  @override
  State<MaktabaFontSizeSection> createState() => MaktabaFontSizeSectionState();
}

class MaktabaFontSizeSectionState extends State<MaktabaFontSizeSection> {
  double? _pendingFontSize;

  @override
  Widget build(BuildContext context) {
    final current = _pendingFontSize ?? widget.fontSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGap.h(AppSize.p8),
        MaktabaFontSizePreview(fontSize: current),
        AppGap.h(AppSize.p8),
        MaktabaFontSizeSlider(
          value: current,
          onChanged: widget.isEnabled
              ? (value) => setState(() => _pendingFontSize = value)
              : null,
          onChangeEnd: widget.isEnabled
              ? (value) {
                  setState(() => _pendingFontSize = null);
                  widget.onChangeEnd(value);
                }
              : null,
        ),
        const MaktabaFontSizeRangeLabels(),
      ],
    );
  }
}
