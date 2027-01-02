import 'package:flutter/widgets.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_tap.dart';

/// Opens the ways to scale: the usual factors, and the sheets that work one
/// out. [onFromWhatYouHave] and [onToYourPan] are null for a recipe that has
/// no use for them.
void openScaleSheet(
  BuildContext context, {
  required Rational current,
  required Future<void> Function(Rational factor) onScale,
  required VoidCallback? onFromWhatYouHave,
  required VoidCallback? onToYourPan,
}) => openAppSheet(
  context,
  title: 'Scale',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final factor in [
        Rational.fromInts(1, 2),
        Rational.one,
        Rational.fromInts(2, 1),
        Rational.fromInts(3, 1),
      ])
        AppTap(
          onTap: () async {
            final chosen = onScale(factor);
            await Navigator.of(context).maybePop();
            await chosen;
          },
          builder: (context, run, {required isSpinning}) => AppRow(
            title: formatMultiplier(factor),
            isChosen: factor == current,
            isChoice: true,
            onOpen: run,
          ),
        ),
      for (final (title, open) in [
        ('From what you have', onFromWhatYouHave),
        ('To your pan', onToYourPan),
      ])
        if (open != null)
          AppRow(
            title: title,
            onOpen: () {
              Navigator.of(context).pop();
              open();
            },
          ),
    ],
  ),
);
