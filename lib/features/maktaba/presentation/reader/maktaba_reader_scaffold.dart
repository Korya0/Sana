import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_desk.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_top_bar.dart';

// Desk, top bar and body shared by the book and tafsir readers.
class MaktabaReaderScaffold extends StatelessWidget {
  const MaktabaReaderScaffold({
    required this.palette,
    required this.title,
    required this.onBack,
    required this.actions,
    required this.body,
    super.key,
    this.onPop,
    this.header,
  });

  final MaktabaReaderPalette palette;
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onPop;
  final List<Widget> actions;
  final Widget? header;
  final Widget body;

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) onPop?.call();
    },
    child: Scaffold(
      backgroundColor: palette.deskTop,
      body: MaktabaReaderDesk(
        palette: palette,
        child: SafeArea(
          child: Column(
            children: [
              MaktabaReaderTopBar(
                title: title,
                palette: palette,
                onBack: onBack,
                actions: actions,
              ),
              ?header,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    ),
  );
}
