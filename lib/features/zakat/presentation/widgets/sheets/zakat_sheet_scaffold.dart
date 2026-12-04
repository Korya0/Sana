import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

class ZakatSheetScaffold extends StatelessWidget {
  const ZakatSheetScaffold({
    required this.title,
    required this.children,
    this.showDoneAction = true,
    this.isSaveEnabled = true,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final bool showDoneAction;
  final bool isSaveEnabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSheetHeader(
          title: title,
          onDismiss: () => Navigator.of(context).pop(),
          saveLabel: AppStrings.save,
          isSaveEnabled: isSaveEnabled,
          onSave: showDoneAction ? () => Navigator.of(context).pop() : null,
        ),
        const AppDivider(),
        Flexible(
          fit: FlexFit.loose,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: AppSize.maxSheetBodyHeight(context),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSize.p16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _buildRows(children),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildRows(List<Widget> children) {
    final rows = <Widget>[];
    var hasRow = false;
    for (final child in children) {
      if (child is AppGap) {
        rows.add(child);
        continue;
      }
      if (hasRow) {
        rows.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSize.p8),
            child: const AppDivider(),
          ),
        );
      }
      rows.add(child);
      hasRow = true;
    }
    return rows;
  }
}
