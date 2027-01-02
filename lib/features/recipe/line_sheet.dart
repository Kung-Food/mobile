import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/shown_amount.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_text.dart';

/// Opens the amount of an ingredient a step names, at the page's scale.
void openLineSheet(
  BuildContext context, {
  required RecipeLine line,
  required Rational factor,
  required AmountView view,
}) {
  final shown = describeShownAmount(line, factor, view);
  openAppSheet(
    context,
    // A line with no food of its own is said whole, under the amount.
    title: line.food ?? 'Ingredient',
    builder: (context) {
      final text = AppText.read(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown.text.isNotEmpty)
            Text(
              shown.text,
              semanticsLabel: shown.isEstimate
                  ? speakEstimate(shown.text)
                  : null,
              style: text.section,
            ),
          if (line.food == null)
            Text(line.text, style: text.body)
          else if (line.note case final note? when note.isNotEmpty)
            Text(note, style: text.body),
          if (shown.isTasteAndAdjust)
            Text('taste and adjust', style: text.muted),
          if (shown.isNotScaled) Text('not scaled', style: text.muted),
        ],
      );
    },
  );
}
