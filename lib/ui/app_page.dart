import 'package:kung_food/ui/app_page_frame.dart';
import 'package:kung_food/ui/app_page_header.dart';
import 'package:material_ui/material_ui.dart';

/// A scrolling page: a title with its actions, a way back when there is one,
/// and the content, at most 640 wide in the middle.
class AppPage extends StatelessWidget {
  const AppPage({
    required this.title,
    required this.children,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppPageFrame(
    child: SingleChildScrollView(
      // The status bar and the shell scroll the primary view to the top.
      primary: true,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageHeader(title: title, actions: actions),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
