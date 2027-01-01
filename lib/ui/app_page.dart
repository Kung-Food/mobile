import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_heading.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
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
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The tab bar and sheets lie lower, so theirs still win at the bottom.
      value: AppLook.styleBottom(brightness).copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppLook.readColors(context).ground,
        body: SafeArea(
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
                      _buildHeader(context),
                      const SizedBox(height: 8),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the title between the way back and the actions, as high on every
  /// page.
  Widget _buildHeader(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        if (ModalRoute.of(context)?.canPop ?? false)
          AppIconButton(
            icon: AppIcon.back,
            label: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        Expanded(
          child: Semantics(
            header: true,
            child: AppHeading(title, style: AppText.read(context).title),
          ),
        ),
        ...actions,
      ],
    ),
  );
}
