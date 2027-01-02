/// A recipe as a fake server has it, in the shapes of the API document.
class FakeRecipe {
  FakeRecipe(
    this.id, {
    String? title,
    this.tags = const [],
    this.ingredients = const [],
    this.notes = const [],
    this.steps = const [],
    this.totalMinutes,
    this.lastCookedOn,
    this.photoVersion,
    this.cookbookIds = const [],
    this.verdicts = const [],
    this.photoState = 'Ready',
    this.photoEdges = const [160, 320, 640],
    this.detail = const {},
  }) : title = title ?? 'Recipe $id';

  final String id;
  String title;
  List<String> tags;
  List<String> ingredients;
  List<String> notes;
  List<String> steps;
  int? totalMinutes;
  String? lastCookedOn;

  /// What reading the recipe answers in place of what is made from the rest.
  Map<String, Object?> detail;

  /// Null for none.
  String? photoVersion;

  /// The server's word for how far the photo is.
  String photoState;

  List<int> photoEdges;

  List<String> cookbookIds;

  /// Who thought what: an eater's name, and the server's word for the verdict.
  List<(String, String)> verdicts;

  static const _at = '2026-01-01T10:00:00Z';

  /// The recipe's item in the recipe list.
  Map<String, Object?> buildListing() => {
    'id': id,
    'title': title,
    'createdAt': _at,
    'updatedAt': _at,
    'tags': tags,
    'totalMinutes': ?totalMinutes,
    'lastCookedOn': ?lastCookedOn,
    if (cookbookIds.isNotEmpty) 'cookbookIds': cookbookIds,
    if (verdicts.isNotEmpty)
      'verdicts': [
        for (final (name, verdict) in verdicts)
          {
            'eaterId': 'eater-$name',
            'eaterName': name,
            'verdict': verdict,
            'cookedOn': lastCookedOn ?? '2026-01-01',
          },
      ],
    'photo': ?_buildPhoto(),
    'addedLater': 'kept as it came',
  };

  /// What reading the recipe answers.
  Map<String, Object?> buildDetail() => {
    'id': id,
    'title': title,
    'createdAt': _at,
    'updatedAt': _at,
    'version': 1,
    'ingredientGroups': [
      {
        'id': 'group-$id',
        'name': null,
        'lines': [
          for (final (at, text) in ingredients.indexed)
            {
              'id': 'line-$id-$at',
              'text': text,
              'quantity': null,
              'unit': null,
              'food': null,
              'note': null,
              'quantityTo': null,
            },
        ],
      },
    ],
    'stepGroups': [
      {
        'id': 'steps-$id',
        'name': null,
        'steps': [
          for (final (at, text) in steps.indexed)
            {'id': 'step-$id-$at', 'text': text, 'links': <Object>[]},
        ],
      },
    ],
    if (notes.isNotEmpty) 'notes': notes,
    if (tags.isNotEmpty) 'tags': tags,
    'photo': ?_buildPhoto(),
    'addedLater': 'kept as it came',
    ...detail,
  };

  /// Makes a line as reading a recipe answers it, with [facts] over one with
  /// no amount.
  static Map<String, Object?> buildLine(
    String id, [
    Map<String, Object?> facts = const {},
  ]) => {
    'id': id,
    'text': '$id as written',
    'quantity': null,
    'unit': null,
    'food': id,
    'note': null,
    'quantityTo': null,
    ...facts,
  };

  /// Makes an exact fraction as the API writes it.
  static Map<String, Object?> buildFraction(int top, [int bottom = 1]) => {
    'numerator': top,
    'denominator': bottom,
  };

  Map<String, Object?>? _buildPhoto() => photoVersion == null
      ? null
      : {
          'state': photoState,
          'width': 1600,
          'height': 1200,
          'placeholder': null,
          'version': photoVersion,
          'variants': [
            for (final edge in photoEdges)
              {'edge': edge, 'width': edge, 'height': edge * 3 ~/ 4},
          ],
          'failureReason': null,
        };
}
