import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_inset_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_dot_ring.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sana/core/constants/app_durations.dart';

/// Home tasbeeh card supporting initial preset chips and active counting state.
class TasbeehCard extends StatefulWidget {
  static const List<String> initialPresets = [
    AppStrings.tasbeehPresetSubhanAllah,
    AppStrings.tasbeehPresetIstighfar,
    AppStrings.tasbeehPresetAlhamdulillah,
  ];

  const TasbeehCard({
    required this.presets,
    required this.onCreateTasbeeh,
    required this.onChangeTasbeeh,
    required this.onPresetSelected,
    required this.onCount,
    super.key,
    this.selectedZikr,
    this.count = 0,
    this.target,
  });

  final List<String> presets;
  final String? selectedZikr;
  final int count;
  final int? target;
  final VoidCallback onCreateTasbeeh;
  final VoidCallback onChangeTasbeeh;
  final ValueChanged<String> onPresetSelected;
  final VoidCallback onCount;

  @override
  State<TasbeehCard> createState() => _TasbeehCardState();
}

class _TasbeehCardState extends State<TasbeehCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: AppDurations.ms260,
  );
  bool _entryDone = false;
  bool _started = false;

  bool get _isInitial => widget.selectedZikr == null;

  @override
  void initState() {
    super.initState();
    _entry.addStatusListener(_onEntryStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion) {
      _entry.value = AppConstants.progressComplete;
      _entryDone = true;
    } else {
      unawaited(_entry.forward());
    }
  }

  void _onEntryStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_entryDone) {
      setState(() => _entryDone = true);
    }
  }

  @override
  void dispose() {
    _entry.removeStatusListener(_onEntryStatus);
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shouldReduceMotion = context.shouldReduceMotion;
    final initial = _InitialBody(
      key: const ValueKey('tasbeeh_initial'),
      presets: widget.presets,
      entry: shouldReduceMotion ? null : _entry,
      onCreate: widget.onCreateTasbeeh,
      onPresetSelected: widget.onPresetSelected,
    );
    final counting = _CountingBody(
      key: const ValueKey('tasbeeh_counting'),
      zikr: widget.selectedZikr ?? widget.presets.firstOrNull ?? '',
      count: widget.count,
      target: widget.target,
      shouldStartCountUp: _entryDone,
      onChange: widget.onChangeTasbeeh,
      onCount: widget.onCount,
    );

    return _CardSurface(
      child: _StateSwitcher(
        showSecond: !_isInitial,
        first: initial,
        second: counting,
      ),
    );
  }
}

/// Initial loading skeleton (L2): real header, bones for guide line and chips.
class TasbeehInitialSkeleton extends StatelessWidget {
  const TasbeehInitialSkeleton({required this.presets, super.key});

  final List<String> presets;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Skeletonizer(
      child: _CardSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Skeleton.keep(
              child: _CardHeader(
                label: AppStrings.addTasbeeh,
                icon: AppIcons.add,
                onTap: _noop,
              ),
            ),
            AppGap.h(AppSize.p16),
            Text(
              AppStrings.tasbeehHint,
              style: AppTextStyles.font12W500Secondary(context),
            ),
            AppGap.h(AppSize.p12),
            _PresetToolbarRow(
              presets: presets,
              onPresetSelected: _noopSelected,
            ),
          ],
        ),
      ),
    ),
  );
}

/// In-use loading skeleton (U2): real header and empty ring, bones for zikr and button.
class TasbeehCountingSkeleton extends StatelessWidget {
  const TasbeehCountingSkeleton({required this.zikr, super.key});

  final String zikr;

  @override
  Widget build(BuildContext context) {
    final size = AppSize.h88;
    return IgnorePointer(
      child: Skeletonizer(
        child: _CardSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Skeleton.keep(
                child: _CardHeader(
                  label: AppStrings.tasbeehChange,
                  icon: AppIcons.edit,
                  onTap: _noop,
                ),
              ),
              AppGap.h(AppSize.p16),
              Row(
                children: [
                  Skeleton.keep(
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: CustomPaint(
                        painter: TasbeehDotRingPainter(
                          filled: 0,
                          filledColor: context.color.primary,
                          trackColor: context.color.trackColor,
                        ),
                      ),
                    ),
                  ),
                  AppGap.w(AppSize.p16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          zikr,
                          maxLines: AppConstants.maxTwoLines,
                          style: AppTextStyles.font16W700Primary(context),
                        ),
                        AppGap.h(AppSize.p12),
                        const AppPrimaryButton(
                          label: AppStrings.continueCounting,
                          isExpanded: true,
                          isCompact: true,
                          onPressed: _noop,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _noop() {}

void _noopSelected(String _) {}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    child: child,
  );
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          AppStrings.chooseOrAddCustomTasbeeh,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font14W700Primary(context),
        ),
      ),
      AppTextButton(label: label, icon: icon, onPressed: onTap),
    ],
  );
}

class _InitialBody extends StatelessWidget {
  const _InitialBody({
    required this.presets,
    required this.onCreate,
    required this.onPresetSelected,
    super.key,
    this.entry,
  });

  final List<String> presets;
  final VoidCallback onCreate;
  final ValueChanged<String> onPresetSelected;
  final Animation<double>? entry;

  @override
  Widget build(BuildContext context) {
    final header = _CardHeader(
      label: AppStrings.addTasbeeh,
      icon: AppIcons.add,
      onTap: onCreate,
    );
    final hint = Text(
      AppStrings.tasbeehHint,
      style: AppTextStyles.font12W500Secondary(context),
    );
    final chips = _PresetToolbarRow(
      presets: presets,
      entry: entry,
      onPresetSelected: onPresetSelected,
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        AppGap.h(AppSize.p16),
        hint,
        AppGap.h(AppSize.p12),
        chips,
      ],
    );

    if (entry == null) return content;
    return AnimatedBuilder(
      animation: entry!,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(entry!.value);
        return Opacity(
          opacity: Curves.easeOut.transform(entry!.value),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * AppConstants.tasbeehEnterRise),
            child: child,
          ),
        );
      },
      child: content,
    );
  }
}

class _PresetToolbarRow extends StatelessWidget {
  const _PresetToolbarRow({
    required this.presets,
    required this.onPresetSelected,
    this.entry,
  });

  final List<String> presets;
  final ValueChanged<String> onPresetSelected;
  final Animation<double>? entry;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSize.r12);
    return Container(
      height: AppSize.h56,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: context.color.dividerColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Row(
          children: [
            for (var i = 0; i < presets.length; i++) ...[
              if (i > 0)
                const AppActionToolbarDivider(direction: Axis.horizontal),
              Expanded(
                child: _PresetChip(
                  label: presets[i],
                  entry: entry,
                  index: i,
                  onTap: () => onPresetSelected(presets[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.index,
    required this.onTap,
    this.entry,
  });

  final String label;
  final int index;
  final VoidCallback onTap;
  final Animation<double>? entry;

  @override
  Widget build(BuildContext context) {
    final chip = AppPressable(
      onPressed: onTap,
      child: SizedBox.expand(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSize.p4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                '${AppConstants.tasbeehDotCount}',
                style: AppTextStyles.font11W700Primary(context),
              ),
            ],
          ),
        ),
      ),
    );

    if (entry == null) return chip;

    final start =
        (index * AppDurations.ms40.inMilliseconds) /
        AppDurations.ms260.inMilliseconds;
    final interval = Interval(
      start,
      math.min(start + AppConstants.tasbeehChipIntervalSpan, 1.0),
    );
    final animation = CurvedAnimation(parent: entry!, curve: interval);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: Curves.easeOut.transform(animation.value),
        child: Transform.translate(
          offset: Offset(
            0,
            (1 - animation.value) * AppConstants.tasbeehChipRise,
          ),
          child: child,
        ),
      ),
      child: chip,
    );
  }
}

class _CountingBody extends StatelessWidget {
  const _CountingBody({
    required this.zikr,
    required this.count,
    required this.onChange,
    required this.onCount,
    super.key,
    this.target,
    this.shouldStartCountUp = true,
  });

  final String zikr;
  final int count;
  final int? target;
  final VoidCallback onChange;
  final VoidCallback onCount;
  final bool shouldStartCountUp;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _CardHeader(
        label: AppStrings.tasbeehChange,
        icon: AppIcons.edit,
        onTap: onChange,
      ),
      AppGap.h(AppSize.p16),
      Row(
        children: [
          TasbeehDotRing(
            count: count,
            target: target,
            shouldStartCountUp: shouldStartCountUp,
          ),
          AppGap.w(AppSize.p16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _ZikrName(name: zikr),
                AppGap.h(AppSize.p12),
                AppPrimaryButton(
                  label: AppStrings.continueCounting,
                  isExpanded: true,
                  isCompact: true,
                  onPressed: onCount,
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

class _ZikrName extends StatelessWidget {
  const _ZikrName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: context.shouldReduceMotion
        ? AppDurations.ms120
        : AppDurations.ms220,
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeIn,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: context.shouldReduceMotion
          ? child
          : AnimatedBuilder(
              animation: animation,
              builder: (context, c) => Transform.translate(
                offset: Offset(
                  0,
                  (1 - animation.value) * AppConstants.tasbeehChipRise,
                ),
                child: c,
              ),
              child: child,
            ),
    ),
    child: Text(
      name,
      key: ValueKey(name),
      maxLines: AppConstants.maxTwoLines,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.font16W700Primary(context),
    ),
  );
}

class _StateSwitcher extends StatefulWidget {
  const _StateSwitcher({
    required this.showSecond,
    required this.first,
    required this.second,
  });

  final bool showSecond;
  final Widget first;
  final Widget second;

  @override
  State<_StateSwitcher> createState() => _StateSwitcherState();
}

class _StateSwitcherState extends State<_StateSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms280,
    value: AppConstants.progressComplete,
  );
  Widget? _outgoing;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onSwitchStatus);
  }

  void _onSwitchStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed &&
        status != AnimationStatus.dismissed) {
      return;
    }
    setState(() {
      _switching = false;
      _outgoing = null;
    });
  }

  @override
  void didUpdateWidget(_StateSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSecond == widget.showSecond) return;

    if (context.shouldReduceMotion) {
      _controller.duration = AppDurations.ms120;
      _outgoing = null;
    } else {
      _controller.duration = AppDurations.ms280;
      _outgoing = oldWidget.showSecond ? oldWidget.second : oldWidget.first;
    }
    _switching = true;
    if (widget.showSecond) {
      unawaited(_controller.forward(from: 0));
    } else {
      unawaited(_controller.reverse(from: 1));
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onSwitchStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.showSecond ? widget.second : widget.first;
    final outgoing = _outgoing;
    final shouldReduceMotion = context.shouldReduceMotion;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final arriving = widget.showSecond
            ? _controller.value
            : 1 - _controller.value;
        final t = _switching ? Curves.easeOutCubic.transform(arriving) : 1.0;
        final leaving = 1 - t;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            if (outgoing != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: leaving,
                    child: shouldReduceMotion
                        ? outgoing
                        : Transform.translate(
                            offset: Offset(
                              0,
                              -AppConstants.tasbeehStateSlide * t,
                            ),
                            child: outgoing,
                          ),
                  ),
                ),
              ),
            Opacity(
              opacity: t,
              child: shouldReduceMotion
                  ? current
                  : Transform.translate(
                      offset: Offset(
                        0,
                        AppConstants.tasbeehStateSlide * (1 - t),
                      ),
                      child: current,
                    ),
            ),
          ],
        );
      },
    );
  }
}
