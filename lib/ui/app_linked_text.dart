import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Text in which some words can be tapped, underlined with dots.
class AppLinkedText extends StatefulWidget {
  const AppLinkedText({required this.pieces, this.style, super.key});

  /// The words in order, each with what a tap on them does, if anything.
  final List<(String, VoidCallback?)> pieces;

  final TextStyle? style;

  @override
  State<AppLinkedText> createState() => _AppLinkedTextState();
}

class _AppLinkedTextState extends State<AppLinkedText> {
  final List<TapGestureRecognizer> _taps = [];

  @override
  void dispose() {
    _dropTaps();
    super.dispose();
  }

  void _dropTaps() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  TapGestureRecognizer _createTap(VoidCallback onTap) {
    final tap = TapGestureRecognizer()..onTap = onTap;
    _taps.add(tap);
    return tap;
  }

  @override
  Widget build(BuildContext context) {
    _dropTaps();
    final ink = Theme.of(context).colorScheme.onSurface;
    return Text.rich(
      TextSpan(
        children: [
          for (final (words, onTap) in widget.pieces)
            TextSpan(
              text: words,
              recognizer: onTap == null ? null : _createTap(onTap),
              style: onTap == null
                  ? null
                  : TextStyle(
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                      decorationColor: ink,
                      decorationThickness: 2,
                    ),
            ),
        ],
      ),
      style: widget.style,
    );
  }
}
