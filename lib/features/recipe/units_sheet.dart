import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_tap.dart';

/// Opens the units amounts can be shown in. A choice closes it.
void openUnitsSheet(
  BuildContext context, {
  required AmountView current,
  required Future<void> Function(AmountView view) onChoose,
}) => openAppSheet(
  context,
  title: 'Units',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final view in AmountView.values)
        AppTap(
          onTap: () async {
            final chosen = onChoose(view);
            await Navigator.of(context).maybePop();
            await chosen;
          },
          builder: (context, run, {required isSpinning}) => AppRow(
            title: describeView(view),
            isChosen: view == current,
            isChoice: true,
            onOpen: run,
          ),
        ),
    ],
  ),
);
