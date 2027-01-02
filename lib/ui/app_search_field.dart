import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A field to search with, which has a button that empties it while it has
/// text. The keyboard's search key does the work of [onSearch].
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
    super.key,
  });

  /// What a screen reader calls the field.
  final String label;

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    OutlineInputBorder buildBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [
          MergeSemantics(
            child: Semantics(
              label: label,
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                inputFormatters: [LengthLimitingTextInputFormatter(200)],
                onSubmitted: (_) => onSearch(),
                textInputAction: TextInputAction.search,
                autocorrect: false,
                style: text.body,
                decoration: InputDecoration(
                  hintText: hint,
                  hintMaxLines: 1,
                  hintStyle: text.body.copyWith(color: colors.muted),
                  filled: true,
                  fillColor: colors.surface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  prefixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 12,
                      end: 8,
                    ),
                    child: Icon(AppIcon.search.data, color: colors.muted),
                  ),
                  prefixIconConstraints: const BoxConstraints(),
                  suffixIcon: SizedBox(width: value.text.isEmpty ? 8 : 48),
                  suffixIconConstraints: const BoxConstraints(),
                  enabledBorder: buildBorder(colors.lineStrong),
                  focusedBorder: buildBorder(colors.link, 2),
                ),
              ),
            ),
          ),
          if (value.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear the search',
              onPressed: onClear,
              icon: Icon(AppIcon.close.data, color: colors.ink),
            ),
        ],
      ),
    );
  }
}
