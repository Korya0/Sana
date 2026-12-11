import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/overlays/app_help_page.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

class AppHelpDialog extends StatefulWidget {
  const AppHelpDialog({
    required this.title,
    required this.pages,
    super.key,
  });

  final String title;
  final List<AppHelpPage> pages;

  @override
  State<AppHelpDialog> createState() => _AppHelpDialogState();
}

class _AppHelpDialogState extends State<AppHelpDialog> {
  late final PageController _pageController = PageController();
  int _page = 0;

  bool get _isFirst => _page == 0;
  bool get _isLast => _page == widget.pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int target) {
    if (target < 0 || target >= widget.pages.length) return;
    if (context.shouldReduceMotion) {
      _pageController.jumpToPage(target);
      return;
    }
    unawaited(
      _pageController.animateToPage(
        target,
        duration: AppDurations.ms220,
        curve: AppCurves.easeOutCubic,
      ),
    );
  }

  void _next() {
    if (_isLast) return;
    _goToPage(_page + 1);
  }

  void _previous() {
    if (_isFirst) return;
    _goToPage(_page - 1);
  }

  void _close() => context.popOnce();

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final dotDuration = context.shouldReduceMotion
        ? Duration.zero
        : AppDurations.ms200;
    final fadeDuration = context.shouldReduceMotion
        ? Duration.zero
        : AppDurations.ms180;

    return Padding(
      padding: EdgeInsets.all(AppSize.p16),
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(
                title: widget.title,
                onDismiss: _close,
              ),
              AppGap.h(AppSize.p8),

              // Swipeable illustration container
              Flexible(
                fit: FlexFit.loose,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: AppSize.h210),
                  child: Container(
                    height: AppSize.h210,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: color.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(AppSize.r16),
                      border: Border.all(
                        color: color.dividerColor,
                        width: AppSize.borderWidth,
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) => PageView.builder(
                        controller: _pageController,
                        itemCount: widget.pages.length,
                        onPageChanged: (index) => setState(() => _page = index),
                        itemBuilder: (context, index) => Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSize.p12,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth,
                                ),
                                child: widget.pages[index].illustration,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AppGap.h(AppSize.p16),

              // Step text
              SizedBox(
                height: AppSize.h88,
                child: AnimatedSwitcher(
                  duration: fadeDuration,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    alignment: AlignmentDirectional.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(_page),
                    child: Text(
                      widget.pages[_page].stepText,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.font14W500Primary(context),
                    ),
                  ),
                ),
              ),
              AppGap.h(AppSize.p8),

              // Progress dots
              Align(
                alignment: AlignmentDirectional.center,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.pages.length; i++)
                        AnimatedContainer(
                          duration: dotDuration,
                          width: i == _page ? AppSize.w22 : AppSize.w8,
                          height: AppSize.h8,
                          margin: EdgeInsets.symmetric(
                            horizontal: AppSize.p4,
                          ),
                          decoration: BoxDecoration(
                            color: i == _page
                                ? color.iconBrand
                                : color.dividerColor,
                            borderRadius: BorderRadius.circular(
                              AppSize.circularRadius,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              AppGap.h(AppSize.p16),

              // Actions: Next/GotIt + Previous
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: _isLast ? AppStrings.helpGotIt : AppStrings.next,
                      onPressed: _isLast ? _close : _next,
                    ),
                  ),
                  AppGap.w(AppSize.p12),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.previous,
                      variant: AppButtonVariant.secondary,
                      onPressed: _isFirst ? null : _previous,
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
