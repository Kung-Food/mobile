import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A row of a list, read by a screen reader as one thing.
class AppRow extends StatelessWidget {
  const AppRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onOpen,
    this.isChosen = false,
    this.isChoice = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// What stands at the end of the row. Nothing in it can be tapped, since the
  /// row is one thing for a screen reader.
  final Widget? trailing;

  /// Opens what the row stands for, and gives the row a chevron. Nothing
  /// waits for it.
  final VoidCallback? onOpen;

  /// Gives the row a tick in place of the chevron.
  final bool isChosen;

  /// A tap picks the row and opens nothing, so it has no chevron.
  final bool isChoice;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    // Very large text leaves no room for whole words beside the picture.
    final leadingIsAbove = MediaQuery.textScalerOf(context).scale(10) >= 15;
    return MergeSemantics(
      child: Semantics(
        button: onOpen != null,
        selected: isChosen ? true : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onOpen,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Row(
                      children: [
                        if (leading case final leading?
                            when !leadingIsAbove) ...[
                          leading,
                          const SizedBox(width: 14),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (leading case final leading?
                                  when leadingIsAbove)
                                leading,
                              Text(title, style: text.body),
                              if (subtitle case final subtitle?)
                                Text(subtitle, style: text.muted),
                            ],
                          ),
                        ),
                        if (trailing case final trailing?) ...[
                          const SizedBox(width: 12),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth * 0.4,
                            ),
                            child: DefaultTextStyle.merge(
                              style: text.muted,
                              child: trailing,
                            ),
                          ),
                        ],
                        if (isChosen) ...[
                          const SizedBox(width: 8),
                          Icon(AppIcon.chosen.data, color: colors.ink),
                        ] else if (onOpen != null && !isChoice) ...[
                          const SizedBox(width: 8),
                          Icon(AppIcon.open.data, color: colors.muted),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
