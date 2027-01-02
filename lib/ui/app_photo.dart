import 'package:flutter/foundation.dart';
import 'package:kung_food/ui/cover/app_cover.dart';
import 'package:material_ui/material_ui.dart';

/// A photo that fills its box, or the drawn cover of [title] while there is
/// none or when it cannot be shown. A screen reader is not told of it.
class AppPhoto extends StatelessWidget {
  const AppPhoto({required this.title, this.bytes, super.key});

  final String title;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) => switch (bytes) {
    null => AppCover(title: title),
    final bytes => Image.memory(
      bytes,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) => AppCover(title: title),
    ),
  };
}
