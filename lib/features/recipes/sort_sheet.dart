import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_order.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_tap.dart';

/// Opens the orders of a kitchen's list. A choice closes it.
void openSortSheet(BuildContext context, Kitchen kitchen) => openAppSheet(
  context,
  title: 'Sort',
  builder: (context) => _Orders(kitchen),
);

class _Orders extends ConsumerWidget {
  const _Orders(this.kitchen);

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownRecipesProvider(kitchen));
    final isSearching = shown?.term.isNotEmpty ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final order in [if (isSearching) null, ...RecipeOrder.values])
          AppTap(
            onTap: () async {
              final choices = ref.read(recipeChoicesProvider(kitchen).notifier);
              final chosen = choices.chooseOrder(order);
              await Navigator.of(context).maybePop();
              await chosen;
            },
            builder: (context, run, {required isSpinning}) => AppRow(
              title: describeOrder(order),
              isChosen: shown?.order == order,
              isChoice: true,
              onOpen: run,
            ),
          ),
      ],
    );
  }
}
