import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_scroll_restorer.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_loading_view.dart';

class MaktabaTafsirView extends StatelessWidget {
  const MaktabaTafsirView({required this.slug, required this.surah, super.key});

  final String slug;
  final int surah;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaTafsirCubit>(
    create: (_) {
      final cubit = sl<MaktabaTafsirCubit>();
      unawaited(cubit.load(slug, surah));
      return cubit;
    },
    child: _MaktabaTafsirContent(slug: slug, surah: surah),
  );
}

class _MaktabaTafsirContent extends StatefulWidget {
  const _MaktabaTafsirContent({required this.slug, required this.surah});

  final String slug;
  final int surah;

  @override
  State<_MaktabaTafsirContent> createState() => _MaktabaTafsirContentState();
}

class _MaktabaTafsirContentState extends State<_MaktabaTafsirContent>
    with WidgetsBindingObserver {
  // Reading position: restored once after the first frame, saved on scroll end
  final ScrollController _scrollController = ScrollController();
  late final MaktabaScrollRestorer _scrollRestorer = MaktabaScrollRestorer(
    _scrollController,
  );
  MaktabaTafsirCubit? _cubit;
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit ??= context.read<MaktabaTafsirCubit>();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Keep the position when the app goes to the background; the system may
    // kill it before the page gets a chance to dispose.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _savePosition();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // A restore that never ran would save a stale offset over the stored
    // position, so it is skipped — the stored value is still correct.
    if (!_scrollRestorer.isRestoring) _savePosition();
    _scrollController.dispose();
    super.dispose();
  }

  // Jumps to the stored offset once, the first time this surah is shown
  void _restoreIfNeeded(MaktabaTafsirState state) {
    if (_restored || state is! MaktabaTafsirLoaded) return;
    _restored = true;
    _scrollRestorer.restore(state.restoreOffset);
  }

  // Stores where the user stopped in this surah; best effort.
  void _savePosition() {
    if (_scrollRestorer.isRestoring) return;
    final cubit = _cubit;
    if (cubit == null || cubit.isClosed) return;
    // The controller is already detached during dispose, so the remembered
    // offset is used instead of falling back to 0.
    final offset = _scrollRestorer.lastOffset;
    if (offset == null) return;
    unawaited(cubit.savePosition(offset));
  }

  @override
  Widget build(BuildContext context) {
    final surahName =
        widget.surah >= 1 && widget.surah <= maktabaSurahNames.length
        ? maktabaSurahNames[widget.surah - 1]
        : '';
    final title = surahName.isEmpty
        ? maktabaTafsirTitle(widget.slug)
        : AppStrings.maktabaSurahTitle(surahName);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _savePosition();
      },
      child: Scaffold(
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            _scrollRestorer.remember(notification.metrics.pixels);
            if (notification is ScrollEndNotification) _savePosition();
            return false;
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Header
              CommonSliverAppBar(
                title: title,
                showBack: true,
                onBackPressed: () => context.pop(),
              ),

              // Body
              SliverLayoutBuilder(
                builder: (context, sliverConstraints) {
                  // The state views centre inside the space left by the app bar.
                  final fillHeight = sliverConstraints.remainingPaintExtent;
                  return BlocBuilder<MaktabaTafsirCubit, MaktabaTafsirState>(
                    builder: (context, state) {
                      _restoreIfNeeded(state);
                      return switch (state) {
                        MaktabaTafsirLoaded(:final ayahs) =>
                          SliverMainAxisGroup(
                            slivers: [
                              // Source label
                              SliverPadding(
                                padding: EdgeInsets.only(
                                  left: AppSize.p16,
                                  right: AppSize.p16,
                                  top: AppSize.p8,
                                ),
                                sliver: SliverToBoxAdapter(
                                  child: Text(
                                    maktabaTafsirTitle(widget.slug),
                                    style: AppTextStyles.font12W700Brand(
                                      context,
                                    ),
                                  ),
                                ),
                              ),

                              // Ayahs
                              AppSliverList(
                                padding: EdgeInsets.only(
                                  left: AppSize.p16,
                                  right: AppSize.p16,
                                  top: AppSize.p12,
                                ),
                                itemCount: ayahs.length,
                                separatorBuilder: (_, _) =>
                                    AppGap.h(AppSize.p8),
                                itemBuilder: (context, index) =>
                                    _TafsirAyahCard(ayah: ayahs[index]),
                              ),
                              SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                            ],
                          ),
                        MaktabaTafsirError(:final message) =>
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: AppErrorView(
                              message: message,
                              onRetry: () => unawaited(
                                context.read<MaktabaTafsirCubit>().retry(),
                              ),
                              fillHeight: fillHeight,
                            ),
                          ),
                        MaktabaTafsirInitial() ||
                        MaktabaTafsirLoading() => const SliverFillRemaining(
                          hasScrollBody: false,
                          child: MaktabaLoadingView(
                            message: AppStrings.maktabaLoadingTafsir,
                          ),
                        ),
                      };
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TafsirAyahCard extends StatelessWidget {
  const _TafsirAyahCard({required this.ayah});

  final TafsirAyahEntity ayah;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.all(AppSize.p12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ayah number
        Text(
          AppStrings.maktabaAyahNumber(ayah.number),
          maxLines: AppConstants.maxOneLine,
          style: AppTextStyles.font12W700Brand(context),
        ),
        AppGap.h(AppSize.p8),

        // Quran text
        SelectableText(
          ayah.text,
          textDirection: TextDirection.rtl,
          style: AppTextStyles.fontQuran24W400Primary(
            context,
          ).copyWith(height: AppConstants.lineHeightQuran),
        ),
        AppGap.h(AppSize.p12),

        // Tafsir label
        Row(
          children: [
            Icon(
              AppIcons.maktabaTafsir,
              size: AppSize.icon16,
              color: context.color.iconSecondary,
            ),
            AppGap.w(AppSize.p4),
            Text(
              AppStrings.maktabaTafsirLabel,
              maxLines: AppConstants.maxOneLine,
              style: AppTextStyles.font12W700Primary(context),
            ),
          ],
        ),
        AppGap.h(AppSize.p8),

        // Tafsir text
        Text(
          ayah.tafsir.isEmpty ? AppStrings.maktabaTafsirNoText : ayah.tafsir,
          style: ayah.tafsir.isEmpty
              ? AppTextStyles.font12W500Secondary(context)
              : AppTextStyles.font16W500Primary(
                  context,
                ).copyWith(height: AppConstants.lineHeightZikr),
        ),
      ],
    ),
  );
}
