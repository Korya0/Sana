import 'package:flutter/material.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';

class QuranErrorWidget extends StatelessWidget {
  const QuranErrorWidget({
    required this.message,
    super.key,
    this.onRetry,
    this.fillHeight,
    this.isEmbedded = true,
  });

  final String message;
  final VoidCallback? onRetry;
  final double? fillHeight;
  final bool isEmbedded;

  @override
  Widget build(BuildContext context) => AppErrorView(
    message: message,
    onRetry: onRetry,
    fillHeight: fillHeight,
    isEmbedded: isEmbedded,
  );
}
