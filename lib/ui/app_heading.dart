import 'package:flutter/widgets.dart';

/// The title of a page or a sheet. It grows with the phone's text size up to
/// twice its own, as the phone's own titles do, so that its words stay whole.
class AppHeading extends StatelessWidget {
  const AppHeading(this.words, {required this.style, super.key});

  final String words;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 2,
    child: Text(words, style: style),
  );
}
