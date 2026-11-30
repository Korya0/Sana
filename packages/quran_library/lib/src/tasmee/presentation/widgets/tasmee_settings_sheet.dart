/// bottomSheet إعدادات التسميع — النموذج المحلي.
library;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../quran.dart' as q;
import '../../../core/utils/app_colors.dart';
import '../../controller/tasmee_ctrl.dart';

/// يفتح bottomSheet إعدادات التسميع.
Future<void> showTasmeeSettingsSheet({
  required BuildContext context,
  required bool isDark,
  q.TasmeeStyle? style,
  String? languageCode,
  Future<void> Function()? onModelDownloaded,
}) async {
  final defaults = style ??
      q.TasmeeTheme.of(context)?.style ??
      q.TasmeeStyle.defaults(isDark: isDark, context: context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor:
        defaults.backgroundColor ?? AppColors.getBackgroundColor(isDark),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .7,
    ),
    builder: (_) => _TasmeeSettingsSheet(
      defaults: defaults,
      isDark: isDark,
      onModelDownloaded: onModelDownloaded,
    ),
  );
}

class _TasmeeSettingsSheet extends StatefulWidget {
  const _TasmeeSettingsSheet({
    required this.defaults,
    required this.isDark,
    required this.onModelDownloaded,
  });

  final q.TasmeeStyle defaults;
  final bool isDark;
  final Future<void> Function()? onModelDownloaded;

  @override
  State<_TasmeeSettingsSheet> createState() => _TasmeeSettingsSheetState();
}

class _TasmeeSettingsSheetState extends State<_TasmeeSettingsSheet> {
  @override
  Widget build(BuildContext context) {
    final textColor =
        widget.defaults.textColor ?? AppColors.getTextColor(widget.isDark);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: GetBuilder<TasmeeCtrl>(
          id: TasmeeUpdateIds.control,
          builder: (ctrl) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                widget.defaults.settingsLabel ?? 'إعدادات التسميع',
                textAlign: TextAlign.center,
                style: _titleStyle(textColor),
              ),
              const SizedBox(height: 12),
              _offlineSection(
                ctrl,
                textColor,
                Theme.of(context).colorScheme,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _titleStyle(Color textColor) => TextStyle(
        color: textColor,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        fontFamily: 'cairo',
        package: 'quran_library',
      );

  TextStyle _bodyStyle(Color textColor, {double alpha = 1}) => TextStyle(
        color: textColor.withValues(alpha: alpha),
        fontSize: 13,
        fontFamily: 'cairo',
        package: 'quran_library',
      );

  /// قسم النموذج المحلي: حالة/تنزيل.
  Widget _offlineSection(
    TasmeeCtrl ctrl,
    Color textColor,
    ColorScheme colorScheme,
  ) {
    final state = ctrl.state;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (state.isDownloadingModel.value) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: state.modelDownloadProgress.value == 0
                    ? null
                    : state.modelDownloadProgress.value,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'جارٍ تنزيل نموذج التسميع — '
              '${(state.modelDownloadProgress.value * 100).toInt()}%',
              textAlign: TextAlign.center,
              style: _bodyStyle(textColor, alpha: .8),
            ),
          ] else if (state.isModelReady.value)
            Column(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 24,
                  color: widget.defaults.correctColor,
                ),
                const SizedBox(height: 8),
                Text(
                  'النموذج جاهز — يمكنك التسميع دون إنترنت',
                  textAlign: TextAlign.center,
                  style: _bodyStyle(textColor, alpha: .8),
                ),
              ],
            )
          else ...[
            Text(
              'نزّل النموذج مرة واحدة ليعمل التسميع دون إنترنت.',
              textAlign: TextAlign.center,
              style: _bodyStyle(textColor, alpha: .8),
            ),
            const SizedBox(height: 16),
            _DownloadModelButton(
              label:
                  widget.defaults.modelDownloadTitle ?? 'تنزيل نموذج التسميع',
              backgroundColor:
                  widget.defaults.accentColor ?? colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              onPressed: () => _downloadModel(ctrl),
            ),
          ],
          if (state.lastError.value.isNotEmpty &&
              !state.isModelReady.value) ...[
            const SizedBox(height: 12),
            Text(
              state.lastError.value,
              textAlign: TextAlign.center,
              style: _bodyStyle(widget.defaults.incorrectColor ?? textColor),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _downloadModel(TasmeeCtrl ctrl) async {
    final downloaded = await ctrl.downloadModelIfNeeded();
    final onModelDownloaded = widget.onModelDownloaded;
    if (!downloaded || onModelDownloaded == null || !mounted) return;
    Navigator.of(context).pop();
    await onModelDownloaded();
  }
}

class _PulsingDownloadIcon extends StatefulWidget {
  const _PulsingDownloadIcon({required this.color});

  final Color color;

  @override
  State<_PulsingDownloadIcon> createState() => _PulsingDownloadIconState();
}

class _PulsingDownloadIconState extends State<_PulsingDownloadIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween<double>(begin: .88, end: 1.12)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: _scale,
        child: Icon(Icons.download_rounded, size: 22, color: widget.color),
      );
}

class _DownloadModelButton extends StatelessWidget {
  const _DownloadModelButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PulsingDownloadIcon(color: foregroundColor),
              const SizedBox(width: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'cairo',
                  package: 'quran_library',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
