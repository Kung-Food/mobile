import 'package:kung_food/ui/app_heading.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The title of a page between the way back and its actions, as high on every
/// page.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    required this.title,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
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
