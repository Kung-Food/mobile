import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A field for an address: its name above, an example inside, and what is
/// wrong with it under it, which a screen reader says. Nothing is corrected or
/// capitalised, and the keyboard's Done does the work of [onSubmit].
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.controller,
    this.example,
    this.error,
    this.onSubmit,
    this.onChanged,
    this.help,
    this.keyboardType = TextInputType.url,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? example;
  final String? error;

  /// The work of Done.
  final Future<void> Function()? onSubmit;

  final ValueChanged<String>? onChanged;

  /// What is said under the field about what is in it.
  final String? help;

  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    OutlineInputBorder buildBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    final edge = error == null ? colors.lineStrong : colors.badInk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field itself says the name.
        ExcludeSemantics(child: Text(label, style: text.strongBody)),
        const SizedBox(height: 6),
        AppTap(
          onTap: onSubmit,
          builder: (context, run, {required isSpinning}) => MergeSemantics(
            child: Semantics(
              label: label,
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: (_) => run?.call(),
                keyboardType: keyboardType,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                enableSuggestions: false,
                style: text.body,
                decoration: InputDecoration(
                  hintText: example,
                  hintStyle: text.body.copyWith(color: colors.muted),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: buildBorder(edge),
                  focusedBorder: buildBorder(
                    error == null ? colors.link : colors.badInk,
                    2,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (help case final help?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(help, style: text.muted),
          ),
        if (error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcon.warning.data, color: colors.badInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error,
                      style: text.body.copyWith(color: colors.badInk),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
