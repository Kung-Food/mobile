import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/recipe_filters.dart';
import 'package:kung_food/domain/tag_count.dart';
import 'package:kung_food/domain/tag_key.dart';
import 'package:kung_food/features/recipes/filter_options.dart';
import 'package:kung_food/features/recipes/recipe_choices.dart';
import 'package:kung_food/features/recipes/recipe_words.dart';
import 'package:kung_food/features/recipes/shown_recipes.dart';
import 'package:kung_food/features/shared/person_colours.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_checkbox.dart';
import 'package:kung_food/ui/app_chip.dart';
import 'package:kung_food/ui/app_person_dot.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_text.dart';

/// Opens the filters of a kitchen's list. A tap changes the list at once.
void openFiltersSheet(BuildContext context, Kitchen kitchen) => openAppSheet(
  context,
  title: 'Filters',
  builder: (context) => _Filters(kitchen),
  foot: (context) => _FiltersFoot(kitchen),
);

class _Filters extends ConsumerWidget {
  const _Filters(this.kitchen);

  static const _times = [null, 60, 30];

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(recipeChoicesProvider(kitchen)).filters;
    final options = ref.watch(filterOptionsProvider(kitchen));
    final people = ref.watch(recipePeopleProvider(kitchen));
    final tones = ref.watch(personColoursProvider(kitchen));
    void change(RecipeFilters filters) => ref
        .read(recipeChoicesProvider(kitchen).notifier)
        .changeFilters(filters);
    final chosenTags = {for (final tag in filters.tags) buildTagKey(tag)};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (people.isNotEmpty)
          ..._buildSection(context, 'Liked by', isFirst: true, [
            for (final person in people)
              AppChip(
                label: person.name,
                leading: AppPersonDot(
                  name: person.name,
                  tone: tones[person.id]!,
                ),
                isChosen: filters.liked.contains(person.id),
                onTap: () async => change(filters.toggleLiked(person.id)),
              ),
          ]),
        ..._buildSection(context, 'Time to cook', isFirst: people.isEmpty, [
          for (final minutes in _times)
            AppChip(
              label: describeTimeLimit(minutes),
              isChosen: filters.maxMinutes == minutes,
              onTap: () async => change(filters.changeMaxMinutes(minutes)),
            ),
        ]),
        const SizedBox(height: 8),
        AppCheckbox(
          label: 'Never cooked',
          isChosen: filters.isNeverCooked,
          onChanged: (isChosen) async =>
              change(filters.changeNeverCooked(isChosen)),
        ),
        if (options.cookbooks.isNotEmpty)
          ..._buildSection(context, 'Cookbook', [
            for (final cookbook in options.cookbooks)
              _buildCounted(
                label: cookbook.name,
                count: options.cookbookCounts[cookbook.id] ?? 0,
                isChosen: filters.cookbookId == cookbook.id,
                onToggle: () => change(
                  filters.changeCookbook(
                    filters.cookbookId == cookbook.id ? null : cookbook.id,
                  ),
                ),
              ),
          ]),
        if (options.tags.isNotEmpty)
          ..._buildSection(context, 'Tags', [
            for (final TagCount(:label) in options.tags)
              _buildCounted(
                label: label,
                count: options.tagCounts[buildTagKey(label)] ?? 0,
                isChosen: chosenTags.contains(buildTagKey(label)),
                isFull: chosenTags.length >= RecipeFilters.mostTags,
                onToggle: () => change(filters.toggleTag(label)),
              ),
          ]),
      ],
    );
  }

  List<Widget> _buildSection(
    BuildContext context,
    String heading,
    List<Widget> chips, {
    bool isFirst = false,
  }) => [
    if (!isFirst) const SizedBox(height: 14),
    Semantics(
      header: true,
      child: Text(heading, style: AppText.read(context).strongBody),
    ),
    const SizedBox(height: 4),
    Wrap(spacing: 8, runSpacing: 4, children: chips),
  ];

  /// Builds a chip with a count, off when it would add nothing.
  Widget _buildCounted({
    required String label,
    required int count,
    required bool isChosen,
    required VoidCallback onToggle,
    bool isFull = false,
  }) => AppChip(
    label: label,
    count: count,
    isChosen: isChosen,
    onTap: !isChosen && (count == 0 || isFull) ? null : () async => onToggle(),
  );
}

class _FiltersFoot extends ConsumerWidget {
  const _FiltersFoot(this.kitchen);

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownRecipesProvider(kitchen));
    final show = AppButton(
      label: describeShowCount(shown?.rows.length ?? 0),
      fullWidth: true,
      onTap: () => Navigator.of(context).maybePop(),
    );
    final clear = AppButton(
      label: 'Clear all',
      variant: AppButtonVariant.quiet,
      onTap: () async => ref
          .read(recipeChoicesProvider(kitchen).notifier)
          .changeFilters(const RecipeFilters()),
    );
    // Very large text leaves no room for both side by side.
    if (MediaQuery.textScalerOf(context).scale(10) >= 15) {
      return Column(children: [show, const SizedBox(height: 8), clear]);
    }
    return Row(
      children: [
        Expanded(child: show),
        const SizedBox(width: 8),
        clear,
      ],
    );
  }
}
