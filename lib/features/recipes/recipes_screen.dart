import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/domain/kept_copy.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/list_status.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/features/recipes/filters_sheet.dart';
import 'package:kung_food/features/recipes/kept_recipes.dart';
import 'package:kung_food/features/recipes/recipe_chips.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/recipe_hits.dart';
import 'package:kung_food/features/recipes/recipe_row.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';
import 'package:kung_food/features/shared/photo_fetching.dart';
import 'package:kung_food/features/recipes/sort_sheet.dart';
import 'package:kung_food/platform/device_clock.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_list_page.dart';
import 'package:kung_food/ui/app_notice.dart';
import 'package:kung_food/ui/app_search_field.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// The recipes of a kitchen as the phone keeps them, to search, filter and
/// sort.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({
    required this.kitchen,
    required this.onOpenRecipe,
    super.key,
  });

  final Kitchen kitchen;

  /// Opens a recipe's page, over the context given.
  final void Function(BuildContext context, String title) onOpenRecipe;

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  /// How long after the last key a search answers.
  static const _pause = Duration(milliseconds: 250);

  final TextEditingController _typed = TextEditingController();
  Timer? _waiting;

  Kitchen get _kitchen => widget.kitchen;

  @override
  void dispose() {
    _waiting?.cancel();
    _typed.dispose();
    super.dispose();
  }

  /// Searches for what is in the field.
  void _search() {
    _waiting?.cancel();
    ref.read(recipeChoicesProvider(_kitchen).notifier).changeTerm(_typed.text);
  }

  void _clearSearch() {
    _typed.clear();
    _search();
  }

  void _clearAll() {
    _waiting?.cancel();
    _typed.clear();
    ref.read(recipeChoicesProvider(_kitchen).notifier).clearAll();
  }

  /// Syncs the kitchen as a person asks, with [isRepair] mending its database.
  /// A sync that threw kept nothing.
  Future<SyncOutcome> _sync({bool isRepair = false}) async {
    final syncer = ref.read(recipeSyncerProvider);
    try {
      return await (isRepair
          ? syncer.repairKitchen(_kitchen)
          : syncer.syncKitchen(_kitchen));
    } on Object {
      return const SyncNotKept();
    } finally {
      unawaited(fetchPhotosAndReport(syncer));
    }
  }

  /// Syncs the kitchen, and says when that failed.
  Future<void> _pull() async {
    final toasts = AppToasts.of(context);
    final kitchens = ref.read(kitchenRepositoryProvider);
    final outcome = await _sync();
    if (describeSyncFailure(outcome) case final words?) toasts.fail(words);
    // It may be refused because the person has left the household.
    if (outcome is SyncRefused) {
      try {
        await kitchens.refreshServers();
      } on Object {
        toasts.fail(AppToasts.didNotWork);
      }
    }
  }

  /// Opens the kitchen's database again, reads it, and syncs, replacing it if
  /// its file is damaged.
  Future<void> _readAgain() async {
    ref.invalidate(recipeRepositoryProvider(_kitchen));
    await _sync(isRepair: true);
  }

  @override
  Widget build(BuildContext context) {
    final shown = ref.watch(shownRecipesProvider(_kitchen));
    final tones = ref.watch(personColoursProvider(_kitchen));
    final today = ref.watch(clockProvider).now();
    final rows = shown?.rows ?? const [];
    return AppListPage(
      title: 'Recipes',
      onRefresh: _pull,
      header: [
        _buildControls(context, shown),
        RecipeChips(_kitchen),
        ..._buildState(context, shown),
        const SizedBox(height: 8),
      ],
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final recipe = rows[index];
        return RecipeRow(
          key: ValueKey(recipe.id),
          kitchen: _kitchen,
          recipe: recipe,
          today: today,
          tones: tones,
          match: shown!.matches[recipe.id],
          onOpen: () => widget.onOpenRecipe(context, recipe.title),
        );
      },
    );
  }

  /// Builds the search field with the sort and filters buttons, beside it or
  /// under it when there is no room.
  Widget _buildControls(BuildContext context, ShownRecipes? shown) {
    final on = shown?.filters.countOn ?? 0;
    final field = AppSearchField(
      label: 'Search recipes',
      hint: 'Search a name',
      controller: _typed,
      onChanged: (_) {
        _waiting?.cancel();
        _waiting = Timer(_pause, _search);
      },
      onSearch: () {
        FocusManager.instance.primaryFocus?.unfocus();
        _search();
      },
      onClear: _clearSearch,
    );
    final sort = AppIconButton(
      icon: AppIcon.sort,
      label: 'Sort, ${describeOrder(shown?.order)}',
      onTap: shown == null
          ? null
          : () async => openSortSheet(context, _kitchen),
    );
    final filter = AppButton(
      label: 'Filters',
      icon: AppIcon.filters,
      variant: AppButtonVariant.secondary,
      count: on,
      readAs: on == 0 ? 'Filters' : 'Filters, $on on',
      onTap: () async => openFiltersSheet(context, _kitchen),
    );
    // Beside the buttons the field would cut its hint.
    final isTight =
        MediaQuery.textScalerOf(context).scale(10) >= 11.5 ||
        MediaQuery.sizeOf(context).width < 380;
    if (isTight) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          field,
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [sort, filter],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 4),
        sort,
        const SizedBox(width: 4),
        filter,
      ],
    );
  }

  /// Builds what is said between the controls and the list: how the copy is
  /// going, and what a search or the filters show.
  List<Widget> _buildState(BuildContext context, ShownRecipes? shown) {
    final text = AppText.read(context);
    final progress = ref.watch(keptCopyProvider(_kitchen)).value;
    final status = ref.watch(syncStatusProvider(_kitchen)).value;
    final isRunning = status?.isRunning ?? false;
    final isWhole = progress?.isWhole ?? false;
    Widget space(Widget child) =>
        Padding(padding: const EdgeInsets.only(top: 12), child: child);

    final list = shown == null
        ? null
        : judgeListStatus(
            term: shown.term,
            shown: shown.rows.length,
            total: shown.total,
            isFiltered: shown.filters.countOn > 0 && shown.found.isNotEmpty,
          );
    final isUnread = [
      ref.watch(keptCopyProvider(_kitchen)),
      ref.watch(keptCookbooksProvider(_kitchen)),
      ref.watch(keptOrderProvider(_kitchen)),
      ref.watch(recipeHitsProvider(_kitchen)),
    ].any((read) => read.hasError);
    if (isUnread) {
      return [
        space(
          AppNotice(
            'The recipes on this phone could not be read.',
            actionLabel: 'Try again',
            onAction: _readAgain,
          ),
        ),
      ];
    }
    return [
      if (progress != null && !isWhole)
        if (isRunning)
          space(_buildGettingWords(progress, text))
        else if (describeSyncFailure(status?.last) case final words?)
          space(
            AppNotice(
              status?.last is SyncNotReached
                  ? '$words Your recipes come when there is a connection.'
                  : words,
              actionLabel: 'Try again',
              onAction: _sync,
            ),
          ),
      if (progress != null && progress.leftOut > 0)
        space(Text(describeLeftOut(progress.leftOut), style: text.muted)),
      if (isWhole && progress?.total == 0) ...[
        space(Text('No recipes yet.', style: text.strongBody)),
        Text('Add the first one on ${_kitchen.server.host}.', style: text.body),
      ] else if (list != null && shown!.total > 0) ...[
        space(
          Semantics(
            liveRegion: true,
            child: Text(describeListStatus(list), style: text.muted),
          ),
        ),
        if (shown.rows.isEmpty)
          space(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: 'Clear',
                variant: AppButtonVariant.secondary,
                onTap: () async => _clearAll(),
              ),
            ),
          ),
      ],
    ];
  }

  Widget _buildGettingWords(KeptCopy progress, AppText text) => Semantics(
    liveRegion: progress.kept == 0,
    child: Text(describeCopyProgress(progress), style: text.muted),
  );
}
