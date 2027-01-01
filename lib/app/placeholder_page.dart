import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_text.dart';

/// The page of a screen that is still to be built.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required this.title,
    this.actions = const [],
    this.lead,
    this.children = const [],
    super.key,
  });

  final String title;
  final List<Widget> actions;

  /// What the page has above the sentence.
  final Widget? lead;

  /// What the page has under the sentence.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    actions: actions,
    children: [
      ?lead,
      Text('This screen is not built yet.', style: AppText.read(context).body),
      ...children,
    ],
  );
}
