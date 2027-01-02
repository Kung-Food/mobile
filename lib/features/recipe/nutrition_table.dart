import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/nutrition.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';

/// A recipe's nutrition: what the figures are of, the rows, and what they
/// leave out.
class NutritionTable extends StatelessWidget {
  const NutritionTable({
    required this.nutrition,
    required this.notCounted,
    super.key,
  });

  final Nutrition nutrition;

  /// The text of each line that is not in the figures.
  final List<String> notCounted;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    final colors = AppLook.readColors(context);
    final small = text.muted.copyWith(fontSize: 14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(describeNutritionBasis(nutrition), style: text.body),
        const SizedBox(height: 8),
        for (final row in nutrition.nutrients.map(describeNutrient))
          MergeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(row.isIndented ? 16 : 0, 8, 0, 8),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  children: [
                    Text(
                      row.name,
                      style: row.isIndented ? text.muted : text.body,
                    ),
                    Text(
                      row.text,
                      semanticsLabel: row.spoken,
                      style: text.body.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (notCounted.isNotEmpty)
          Text('Not counted: ${notCounted.join('; ')}.', style: small),
        if (nutrition.nutrients.any((nutrient) => nutrient.isPartial))
          Text(
            '≥ means at least this much: some ingredients have no figure for '
            'it.',
            style: small,
          ),
        Text('An estimate from USDA averages.', style: small),
      ],
    );
  }
}
