import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/recipes/recipe_opener.dart';
import 'package:kung_food/data/recipes/recipe_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/anchor_scaling.dart';
import 'package:kung_food/domain/kept_recipe.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/pan_reading.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/domain/scale_choice.dart';
import 'package:kung_food/features/recipe/from_what_you_have_sheet.dart';
import 'package:kung_food/features/recipe/hold_screen_on.dart';
import 'package:kung_food/features/recipe/ingredient_lines.dart';
import 'package:kung_food/features/recipe/line_sheet.dart';
import 'package:kung_food/features/recipe/note_list.dart';
import 'package:kung_food/features/recipe/nutrition_table.dart';
import 'package:kung_food/features/recipe/recipe_foot.dart';
import 'package:kung_food/features/recipe/recipe_head.dart';
import 'package:kung_food/features/recipe/recipe_page.dart';
import 'package:kung_food/features/recipe/scale_controls.dart';
import 'package:kung_food/features/recipe/scale_sheet.dart';
import 'package:kung_food/features/recipe/step_list.dart';
import 'package:kung_food/features/recipe/to_your_pan_sheet.dart';
import 'package:kung_food/features/recipe/units_sheet.dart';
import 'package:kung_food/features/shared/hand_sync.dart';
import 'package:kung_food/features/shared/kept_recipes.dart';
import 'package:kung_food/features/shared/person_colours.dart';
import 'package:kung_food/features/shared/recipe_link.dart';
import 'package:kung_food/features/shared/unread_recipes_notice.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/platform/device_clock.dart';
import 'package:kung_food/platform/url_link_opener.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_heading.dart';
import 'package:kung_food/ui/app_photo.dart';
import 'package:kung_food/ui/app_photo_page.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// The parts of a recipe, each under its own tab.
enum _Part {
  ingredients('Ingredients'),
  instructions('Instructions'),
  notes('Notes'),
  nutrition('Nutrition');

  const _Part(this.label);

  final String label;
}

/// One recipe, to read and to scale.
class RecipeScreen extends ConsumerStatefulWidget {
  const RecipeScreen({
    required this.kitchen,
    required this.recipeId,
    required this.title,
    required this.onOpenRecipe,
    this.startScale,
    super.key,
  });

  final Kitchen kitchen;
  final String recipeId;

  /// What the page is called until the recipe is read.
  final String title;

  /// The scale of the line this was opened from, which is kept only once
  /// something is chosen here.
  final Rational? startScale;

  /// Opens another recipe, over the context given.
  final void Function(BuildContext context, RecipeLink link) onOpenRecipe;

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> {
  /// The page's own scale and units: those kept when it first read them, or
  /// the scale it was opened with, and then only what is chosen here.
  late Rational? _scale = widget.startScale;
  AmountView? _view;

  _Part _part = _Part.ingredients;
  bool _wasKept = false;

  Kitchen get _kitchen => widget.kitchen;
  String get _id => widget.recipeId;

  // Each is chosen on a page that shows amounts, which has both.
  Future<void> _changeScale(Rational scale) {
    setState(() => _scale = scale);
    return _keepChoice();
  }

  Future<void> _changeView(AmountView view) {
    setState(() => _view = view);
    return _keepChoice();
  }

  Future<void> _keepChoice() => ref
      .read(keptChoiceProvider(_kitchen, _id).notifier)
      .keepChoice(scale: _scale!, view: _view!);

  /// Syncs the kitchen, and then asks for the large photo again.
  Future<void> _pull() async {
    final opener = ref.read(recipeOpenerProvider);
    await pullKitchen(
      syncer: ref.read(recipeSyncerProvider),
      kitchens: ref.read(kitchenRepositoryProvider),
      toasts: AppToasts.of(context),
      kitchen: _kitchen,
    );
    await opener.copyLargePhoto(_kitchen, _id);
  }

  /// Opens the kitchen's database again, and mends it if its file is damaged.
  Future<void> _readAgain() async {
    final syncer = ref.read(recipeSyncerProvider);
    final opener = ref.read(recipeOpenerProvider);
    ref.invalidate(recipeRepositoryProvider(_kitchen));
    await syncByHand(syncer, _kitchen, isRepair: true);
    await opener.copyLargePhoto(_kitchen, _id);
  }

  Future<void> _openLink(Uri address) async {
    final toasts = AppToasts.of(context);
    if (!await ref.read(linkOpenerProvider).openLink(address)) {
      toasts.fail('Could not open the page.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.watch(keptRecipeProvider(_kitchen, _id));
    final choice = ref.watch(keptChoiceProvider(_kitchen, _id));
    final kept = read.value;
    final chosen = choice.value;
    final recipe = kept is RecipeKept ? kept.recipe : null;
    _wasKept |= recipe != null;
    final title = switch (kept) {
      RecipeKept(:final recipe) => recipe.title,
      RecipeUnreadable(:final title) => title ?? widget.title,
      RecipeNotKept() || null => widget.title,
    };
    final isUnread = read.hasError || choice.hasError;
    _scale ??= chosen?.scale;
    _view ??= chosen?.view;
    // Both, so that the page never shows another scale for a moment.
    final shown = switch ((recipe, _scale, _view)) {
      (final recipe?, final scale?, final view?) => (
        recipe,
        ScaleChoice(scale, view),
      ),
      _ => null,
    };
    final tabs = shown == null ? const <_Part>[] : _listParts(shown.$1);
    final part = tabs.contains(_part) ? _part : _Part.ingredients;
    return HoldScreenOn(
      isWanted: recipe != null && !isUnread,
      child: AppPhotoPage(
        title: title,
        photo: _buildPhoto(title, recipe),
        onRefresh: _pull,
        tabs: [for (final tab in tabs) tab.label],
        currentTab: tabs.isEmpty ? 0 : tabs.indexOf(part),
        onSelectTab: (at) => setState(() => _part = tabs[at]),
        head: [
          Semantics(
            header: true,
            child: AppHeading(title, style: AppText.read(context).title),
          ),
          if (isUnread) ...[
            const SizedBox(height: 16),
            UnreadRecipesNotice(onTryAgain: _readAgain),
          ] else if (shown != null)
            RecipeHead(
              recipe: shown.$1,
              factor: shown.$2.scale,
              today: ref.watch(clockProvider).now(),
              tones: ref.watch(personColoursProvider(_kitchen)),
            )
          else if (kept case RecipeNotKept(:final isCopyWhole))
            ..._buildMissing(
              _wasKept && isCopyWhole
                  ? 'This recipe was deleted.'
                  : 'This recipe is not on the phone.',
            )
          else if (kept is RecipeUnreadable)
            ..._buildMissing(
              'This version of the app cannot read this recipe.',
            ),
        ],
        body: shown == null || isUnread
            ? const []
            : [
                _buildPart(context, part, shown.$1, shown.$2),
                RecipeFoot(
                  recipe: shown.$1,
                  cookbooks:
                      ref
                          .watch(keptCookbookNamesProvider(_kitchen, _id))
                          .value ??
                      const [],
                  onOpenLink: _openLink,
                ),
                const SizedBox(height: 12),
                _buildServerButton(),
              ],
      ),
    );
  }

  List<_Part> _listParts(Recipe recipe) => [
    _Part.ingredients,
    _Part.instructions,
    if (recipe.notes.isNotEmpty) _Part.notes,
    if (recipe.nutrition != null) _Part.nutrition,
  ];

  /// Builds the large photo, or else the list one, or else the drawn cover.
  Widget _buildPhoto(String title, Recipe? recipe) {
    final version = recipe?.photoVersion;
    if (version == null) return AppPhoto(title: title);
    final large = ref
        .watch(keptLargePhotoProvider(_kitchen, _id, version))
        .value;
    final small = ref.watch(keptPhotoProvider(_kitchen, _id, version)).value;
    return AppPhoto(title: title, bytes: large ?? small);
  }

  /// Builds what is said of a recipe the page cannot show, and the way to it.
  List<Widget> _buildMissing(String words) => [
    const SizedBox(height: 16),
    Text(words, style: AppText.read(context).body),
    const SizedBox(height: 16),
    _buildServerButton(),
  ];

  Widget _buildServerButton() => AppButton(
    label: 'Open on ${_kitchen.server.host}',
    variant: AppButtonVariant.secondary,
    onTap: () => _openLink(
      Uri.parse(
        '${_kitchen.server.origin}/recipes/${Uri.encodeComponent(_id)}',
      ),
    ),
  );

  Widget _buildPart(
    BuildContext context,
    _Part part,
    Recipe recipe,
    ScaleChoice choice,
  ) {
    final lines = [for (final group in recipe.ingredientGroups) ...group.lines];
    final text = AppText.read(context);
    switch (part) {
      case _Part.ingredients:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScaleControls(
              recipeYield: recipe.recipeYield,
              factor: choice.scale,
              view: choice.view,
              onScale: _changeScale,
              onOpenUnits: () => openUnitsSheet(
                context,
                current: choice.view,
                onChoose: _changeView,
              ),
              onOpenScales: () => _openScales(recipe, choice.scale),
            ),
            const SizedBox(height: 8),
            IngredientLines(
              groups: recipe.ingredientGroups,
              factor: choice.scale,
              view: choice.view,
              onOpenRecipe: (link) => widget.onOpenRecipe(this.context, link),
            ),
          ],
        );
      case _Part.instructions:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (choice.scale != Rational.one)
              Text(
                'Amounts written in the steps are not scaled.',
                style: text.muted,
              ),
            StepList(
              groups: recipe.stepGroups,
              onOpenLine: (id) => openLineSheet(
                this.context,
                line: lines.firstWhere((line) => line.id == id),
                factor: choice.scale,
                view: choice.view,
              ),
            ),
          ],
        );
      case _Part.notes:
        return NoteList(recipe.notes);
      case _Part.nutrition:
        final nutrition = recipe.nutrition!;
        return NutritionTable(
          nutrition: nutrition,
          notCounted: [
            for (final id in nutrition.notCounted)
              for (final line in lines)
                if (line.id == id) line.text,
          ],
        );
    }
  }

  void _openScales(Recipe recipe, Rational factor) {
    final lines = listAnchorLines(recipe.ingredientGroups);
    final pan = findPanInSteps([
      for (final group in recipe.stepGroups)
        for (final step in group.steps) step.text,
    ]);
    openScaleSheet(
      context,
      current: factor,
      onScale: _changeScale,
      onFromWhatYouHave: lines.isEmpty
          ? null
          : () => openFromWhatYouHaveSheet(
              context,
              lines: lines,
              onScale: _changeScale,
            ),
      onToYourPan: pan == null
          ? null
          : () => openToYourPanSheet(
              context,
              recipePan: formatPanInput(pan),
              onScale: _changeScale,
            ),
    );
  }
}
