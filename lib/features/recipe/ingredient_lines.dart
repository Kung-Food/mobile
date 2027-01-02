import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/ingredient_group.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/scale_choice.dart';
import 'package:kung_food/domain/shown_amount.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/features/shared/recipe_link.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tappable.dart';
import 'package:kung_food/ui/app_text.dart';

/// The lines of a recipe at a scale, in their groups. A line that uses another
/// recipe opens it.
class IngredientLines extends StatelessWidget {
  const IngredientLines({
    required this.groups,
    required this.factor,
    required this.view,
    required this.onOpenRecipe,
    super.key,
  });

  final List<IngredientGroup> groups;
  final Rational factor;
  final AmountView view;
  final ValueChanged<RecipeLink> onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    var hasEstimate = false;
    final rows = <Widget>[];
    for (final group in groups) {
      if (group.name case final name? when name.isNotEmpty) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            child: Semantics(
              header: true,
              child: Text(name, style: text.section),
            ),
          ),
        );
      }
      for (final line in group.lines) {
        final shown = describeShownAmount(line, factor, view);
        hasEstimate |= shown.isEstimate;
        rows.add(_buildRow(context, line, shown));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...rows,
        if (hasEstimate)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(weightNote, style: text.muted),
          ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, RecipeLine line, ShownAmount shown) {
    final text = AppText.read(context);
    final colors = AppLook.readColors(context);
    // Very large text leaves no room for the amount beside the name.
    final isAbove = MediaQuery.textScalerOf(context).scale(10) > 13;
    final amount = shown.text.isEmpty
        ? null
        : Text(
            shown.text,
            semanticsLabel: shown.isEstimate ? speakEstimate(shown.text) : null,
            style: text.strongBody.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
    final linked = line.linkedRecipe;
    final times = _scaleLinked(linked?.factor);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(describeLineLabel(line), style: text.body),
        if (shown.isTasteAndAdjust) Text('taste and adjust', style: text.muted),
        if (shown.isNotScaled) Text('not scaled', style: text.muted),
        if (linked != null)
          Text(
            describeLinkedRecipe(
              linked.title,
              times,
              isUnmatched:
                  times == null && (line.quantity != null || line.isAsWritten),
            ),
            style: text.muted.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: colors.muted,
            ),
          ),
      ],
    );
    final content = isAbove
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [?amount, words],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 78, child: amount),
              const SizedBox(width: 12),
              Expanded(child: words),
              if (linked != null)
                Icon(AppIcon.open.data, size: 20, color: colors.muted),
            ],
          );
    final row = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: content,
        ),
      ),
    );
    if (linked == null) return MergeSemantics(child: row);
    return AppTappable(
      onTap: () => onOpenRecipe(
        RecipeLink(linked.id, title: linked.title, startScale: times),
      ),
      child: row,
    );
  }

  /// Gives how much of the linked recipe a line asks for at this scale, null
  /// when it gives no factor or one the app cannot keep.
  Rational? _scaleLinked(Rational? lineFactor) =>
      lineFactor == null ? null : readScale('${lineFactor * factor}');
}
