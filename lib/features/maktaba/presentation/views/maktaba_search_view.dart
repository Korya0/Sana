import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_search_field.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_search_state_body.dart';

class MaktabaSearchView extends StatelessWidget {
  const MaktabaSearchView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaSearchCubit>(
    create: (_) => sl<MaktabaSearchCubit>(),
    child: const _MaktabaSearchContent(),
  );
}

class _MaktabaSearchContent extends StatefulWidget {
  const _MaktabaSearchContent();

  @override
  State<_MaktabaSearchContent> createState() => _MaktabaSearchContentState();
}

class _MaktabaSearchContentState extends State<_MaktabaSearchContent> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<MaktabaSearchCubit>().clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(
        AppConstants.maktabaScrollCacheExtent,
      ),
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaSearch,
          showBack: true,
          onBackPressed: () => context.pop(),
        ),

        // Query
        MaktabaSearchField(controller: _controller, onClear: _clear),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // The state views centre inside the space left by the app bar and
            // the search field.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaSearchCubit, MaktabaSearchState>(
              builder: (context, state) => MaktabaSearchStateBody(
                state: state,
                fillHeight: fillHeight,
                onBookPressed: (book) =>
                    unawaited(MaktabaNavigation.openBook(context, book)),
              ),
            );
          },
        ),
      ],
    ),
  );
}
