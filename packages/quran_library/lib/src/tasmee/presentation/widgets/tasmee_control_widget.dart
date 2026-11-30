/// شريط تحكم التسميع السفلي — يحلّ محل شريط الصوت في وضع التسميع.
///
/// الحالات: خمول (زر تسجيل + إعدادات) / تسجيل (عداد كلمات + إيقاف) /
/// معالجة (انتظار) / خطأ (رسالة + إعادة). عند اكتمال التقييم يفتح
/// bottomSheet النتائج تلقائياً.
library;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../quran.dart' as q;
import '../../../core/utils/app_colors.dart';
import '../../controller/tasmee_ctrl.dart';
import '../../engine/recitation_state.dart';
import 'tasmee_result_sheet.dart';
import 'tasmee_settings_sheet.dart';

class TasmeeControlWidget extends StatefulWidget {
  const TasmeeControlWidget({
    super.key,
    required this.isDark,
    this.languageCode,
    this.style,
  });

  final bool isDark;
  final String? languageCode;

  /// نمط مخصص (أو الافتراضي من TasmeeTheme).
  final q.TasmeeStyle? style;

  @override
  State<TasmeeControlWidget> createState() => _TasmeeControlWidgetState();
}

class _TasmeeControlWidgetState extends State<TasmeeControlWidget> {
  Worker? _resultWorker;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    final ctrl = TasmeeCtrl.instance;
    _resultWorker = ever<RecitationState>(ctrl.state.sessionState, (s) {
      // افتح bottomSheet النتائج تلقائياً عند اكتمال التقييم — مرة لكل
      // جلسة (يُعاد ضبط الحارس عند بدء تسجيل جديد).
      if (s == RecitationState.recording) {
        _sheetOpen = false;
        return;
      }
      if (s == RecitationState.finished && !_sheetOpen && mounted) {
        _openResultSheet();
      }
    });
  }

  /// يفتح bottomSheet النتائج (ويصفّر حارس الفتح عند إغلاقه بأي وسيلة).
  void _openResultSheet() {
    _sheetOpen = true;
    showTasmeeResultSheet(
      context: context,
      isDark: widget.isDark,
      style: widget.style,
      languageCode: widget.languageCode,
    ).then((_) => _sheetOpen = false);
  }

  /// يفتح/يغلق bottomSheet النتائج يدويًا.
  void _toggleResultSheet() {
    if (_sheetOpen) {
      Navigator.of(context).pop();
      return;
    }
    _openResultSheet();
  }

  @override
  void dispose() {
    _resultWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaults = widget.style ??
        q.TasmeeTheme.of(context)?.style ??
        q.TasmeeStyle.defaults(isDark: widget.isDark, context: context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: defaults.height ?? 64,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: defaults.backgroundColor ??
              AppColors.getBackgroundColor(widget.isDark),
          borderRadius: BorderRadius.circular(defaults.borderRadius ?? 12),
          boxShadow: [
            BoxShadow(
              color: defaults.shadowColor ?? Colors.black.withValues(alpha: .2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: GetBuilder<TasmeeCtrl>(
          id: TasmeeUpdateIds.control,
          builder: (ctrl) {
            final state = ctrl.state;
            final sessionState = state.sessionState.value;
            return Row(
              textDirection: TextDirection.rtl,
              children: [
                _TasmeeIconButton(
                  icon: Icons.settings_outlined,
                  caption: defaults.settingsButtonCaption ?? 'تنزيل النموذج',
                  tooltip: defaults.settingsLabel ?? 'إعدادات التسميع',
                  color: defaults.iconColor,
                  onPressed: (sessionState == RecitationState.recording ||
                          sessionState == RecitationState.processing)
                      ? null
                      : () => _openSettingsSheet(
                            ctrl,
                            defaults,
                          ),
                ),
                // زر فتح/إغلاق bottomSheet النتائج (بعد أول تقييم).
                if (state.lastResult.value != null)
                  _TasmeeIconButton(
                    icon: _sheetOpen
                        ? Icons.fact_check_rounded
                        : Icons.fact_check_outlined,
                    caption: defaults.resultsButtonCaption ?? 'النتيجة',
                    tooltip: defaults.resultsToggleLabel ?? 'عرض نتيجة التسميع',
                    color:
                        _sheetOpen ? defaults.accentColor : defaults.iconColor,
                    onPressed: (sessionState == RecitationState.recording ||
                            sessionState == RecitationState.processing)
                        ? null
                        : _toggleResultSheet,
                  ),
                // زر إظهار/إخفاء كل كلمات الصفحة (لا يعمل أثناء التسجيل).
                _TasmeeIconButton(
                  icon: state.showAllWords.value
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  caption: state.showAllWords.value
                      ? defaults.hideWordsCaption ?? 'إخفاء'
                      : defaults.showWordsCaption ?? 'إظهار',
                  tooltip: state.showAllWords.value
                      ? defaults.hideWordsLabel ?? 'إخفاء الكلام'
                      : defaults.showWordsLabel ?? 'إظهار الكلام',
                  color: state.showAllWords.value
                      ? defaults.accentColor
                      : defaults.iconColor,
                  onPressed: sessionState == RecitationState.recording
                      ? null
                      : ctrl.toggleShowAllWords,
                ),
                // زر إعادة التسميع من البداية (إخفاء الكلمات من جديد).
                _TasmeeIconButton(
                  icon: Icons.replay_rounded,
                  caption: defaults.retryCaption ?? 'إعادة',
                  tooltip: defaults.retryLabel ?? 'إعادة التسميع',
                  color: defaults.iconColor,
                  onPressed: (sessionState == RecitationState.recording ||
                          sessionState == RecitationState.processing)
                      ? null
                      : ctrl.retryTasmee,
                ),
                Expanded(child: _buildStatus(ctrl, defaults)),
                _buildAction(ctrl, defaults),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatus(TasmeeCtrl ctrl, q.TasmeeStyle defaults) {
    final state = ctrl.state;
    switch (state.sessionState.value) {
      case RecitationState.recording:
        final done = state.completedWords.value;
        final total = state.totalWords.value;
        return Row(
          children: [
            const _PulsingDot(),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${defaults.recordingLabel ?? 'جارٍ التسميع'}  ($done/$total)',
                style: _textStyle(defaults, alpha: .9),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      case RecitationState.processing:
        return Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                defaults.processingLabel ?? 'جارٍ تحليل التلاوة…',
                style: _textStyle(defaults, alpha: .9),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      case RecitationState.error:
        return Text(
          state.lastError.value.isEmpty
              ? 'تعذّر إكمال التسميع — حاول مجددًا'
              : state.lastError.value,
          style: _textStyle(defaults, color: defaults.incorrectColor),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        );
      default:
        if (state.lastError.value.isNotEmpty &&
            state.lastResult.value == null) {
          return Text(
            state.lastError.value,
            style: _textStyle(defaults, color: defaults.incorrectColor),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          );
        }
        if (state.isPreparingEngine.value) {
          return Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.isDownloadingModel.value
                      ? '${defaults.modelDownloadTitle ?? 'تنزيل النموذج'} '
                          '${(state.modelDownloadProgress.value * 100).toInt()}%'
                      : 'جارٍ تجهيز المحرك…',
                  style: _textStyle(defaults, alpha: .9),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        }
        return Text(
          defaults.startRecordingLabel ?? 'ابدأ التسميع',
          style: _textStyle(defaults),
          overflow: TextOverflow.ellipsis,
        );
    }
  }

  Future<void> _openSettingsSheet(
    TasmeeCtrl ctrl,
    q.TasmeeStyle defaults, {
    Future<void> Function()? onModelDownloaded,
  }) async {
    await showTasmeeSettingsSheet(
      context: context,
      isDark: widget.isDark,
      style: defaults,
      languageCode: widget.languageCode,
      onModelDownloaded: onModelDownloaded,
    );
  }

  Future<void> _startRecording(TasmeeCtrl ctrl, q.TasmeeStyle defaults) async {
    if (ctrl.state.isModelReady.value) {
      await ctrl.startRecording();
      return;
    }
    await _openSettingsSheet(
      ctrl,
      defaults,
      onModelDownloaded: () async {
        if (mounted) await ctrl.startRecording();
      },
    );
  }

  Widget _buildAction(TasmeeCtrl ctrl, q.TasmeeStyle defaults) {
    switch (ctrl.state.sessionState.value) {
      case RecitationState.recording:
        return _RoundActionButton(
          color: defaults.stopButtonColor ?? Colors.red,
          icon: Icons.stop_rounded,
          label: defaults.stopRecordingLabel,
          caption: defaults.stopRecordingCaption ?? 'إيقاف',
          textColor:
              defaults.textColor ?? AppColors.getTextColor(widget.isDark),
          onPressed: ctrl.stopRecording,
        );
      case RecitationState.processing:
        return const SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      default:
        return _RoundActionButton(
          color: defaults.recordButtonColor,
          icon: Icons.mic_rounded,
          label: defaults.startRecordingLabel,
          caption: defaults.startRecordingCaption ?? 'ابدأ',
          textColor:
              defaults.textColor ?? AppColors.getTextColor(widget.isDark),
          onPressed: () => _startRecording(ctrl, defaults),
        );
    }
  }

  TextStyle _textStyle(q.TasmeeStyle defaults, {Color? color, double? alpha}) {
    final base = defaults.textColor ?? AppColors.getTextColor(widget.isDark);
    return TextStyle(
      color: color ?? (alpha == null ? base : base.withValues(alpha: alpha)),
      fontSize: 13,
      fontWeight: FontWeight.w600,
      fontFamily: 'cairo',
      package: 'quran_library',
    );
  }
}

class _TasmeeIconButton extends StatelessWidget {
  const _TasmeeIconButton({
    required this.icon,
    required this.caption,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String caption;
  final String tooltip;
  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 46, height: 52),
      iconSize: 21,
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              caption,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 9,
                height: 1,
                fontFamily: 'cairo',
                package: 'quran_library',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// زر دائري (تسجيل/إيقاف).
class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.caption,
    required this.textColor,
    required this.onPressed,
  });

  final Color? color;
  final IconData icon;
  final String? label;
  final String caption;
  final Color textColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label ?? '',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: color ?? Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(icon, color: Colors.white, size: 26),
              ),
            ),
          ),
          const SizedBox(height: 1),
          SizedBox(
            width: 48,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                caption,
                maxLines: 1,
                style: TextStyle(
                  color: textColor,
                  fontSize: 9,
                  height: 1,
                  fontFamily: 'cairo',
                  package: 'quran_library',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// نقطة نابضة تشير إلى التسجيل الجاري.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: .3, end: 1).animate(_controller),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
