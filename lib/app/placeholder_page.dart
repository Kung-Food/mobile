import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_text.dart';

/// The page of a screen that is still to be built.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required this.title,
    this.children = const [],
    super.key,
  });

  final String title;

  /// What the page has under the sentence.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    children: [
      Text('This screen is not built yet.', style: AppText.read(context).body),
      ...children,
    ],
  );
}
