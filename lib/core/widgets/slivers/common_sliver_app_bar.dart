import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';

class CommonSliverAppBar extends StatelessWidget {
  const CommonSliverAppBar({
    super.key,
    this.title,
    this.onBackPressed,
    this.actions,
    this.isPinned = true,
    this.centerTitle = true,
    this.showBack,
  });

  final String? title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool isPinned;
  final bool centerTitle;

  /// Overrides back visibility.
  ///
  /// Tab roots inside a stateful shell pass `false`: their nested navigator can
  /// report `canPop` while a bottom sheet or dialog is open, even though the tab
  /// has no screen to return to. Pushed screens keep the navigator check.
  final bool? showBack;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return SliverAppBar(
      backgroundColor: context.color.scaffoldBackgroundColor,
      elevation: AppConstants.elevationNone,
      scrolledUnderElevation: AppConstants.elevationNone,
      floating: !isPinned,
      snap: !isPinned,
      pinned: isPinned,
      automaticallyImplyLeading: false,
      leading: _canGoBack(context)
          ? Center(
              child: AppIconButton(
                icon: AppIcons.back,
                tooltip: AppStrings.back,
                onPressed: onBackPressed ?? () => context.popOnce(),
              ),
            )
          : null,
      title: title == null
          ? null
          : Text(
              title,
              maxLines: AppConstants.maxOneLine,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font16W700Primary(context),
            ),
      centerTitle: centerTitle,
      titleSpacing: AppSize.p16,
      actionsPadding: EdgeInsetsDirectional.only(end: AppSize.p16),
      // Actions normally size themselves to their tap targets (48px) or to a
      // text button whose label already ellipsizes. A hard width cap here
      // overflowed the inner Row when a text action was present, so the title
      // is allowed to shrink with its own ellipsis instead.
      actions: actions,
    );
  }

  bool _canGoBack(BuildContext context) =>
      showBack ?? (onBackPressed != null || Navigator.of(context).canPop());
}
