import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_entry.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_row.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_scaffold.dart';

export 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_entry.dart';

class MaktabaSectionSheet extends StatelessWidget {
  const MaktabaSectionSheet({
    required this.entries,
    super.key,
    this.selectedName,
    this.selectedNumber,
    this.description,
  });

  final List<MaktabaSectionEntry> entries;
  final String? selectedName;
  final int? selectedNumber;
  final String? description;

  @override
  Widget build(BuildContext context) => MaktabaSheetScaffold(
    title: AppStrings.maktabaSectionsSheetTitle,
    description: description,
    onDismiss: () => context.pop(),
    children: [
      for (final entry in entries)
        MaktabaSectionRow(
          entry: entry,
          isSelected: selectedNumber != null
              ? entry.number == selectedNumber
              : entry.name == selectedName,
        ),
    ],
  );
}
