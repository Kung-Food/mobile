import 'package:kung_food/domain/recipe_verdict.dart';
import 'package:kung_food/domain/search_words.dart';
import 'package:kung_food/domain/tag_key.dart';
import 'package:kung_food/domain/verdict_kind.dart';

/// A recipe as the list shows it.
class RecipeEntry {
  RecipeEntry({
    required this.id,
    required this.title,
    required this.createdAt,
    this.tags = const [],
    this.updatedAt,
    this.lastViewedAt,
    this.lastCookedOn,
    this.totalMinutes,
    this.verdicts = const [],
    this.cookbookIds = const {},
    this.photoVersion,
  });

  final String id;
  final String title;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastViewedAt;

  /// The day, at midnight UTC.
  final DateTime? lastCookedOn;

  final int? totalMinutes;
  final List<RecipeVerdict> verdicts;
  final Set<String> cookbookIds;

  /// Null when the recipe has no photo that is ready.
  final String? photoVersion;

  /// The key of each of [tags], in their order.
  late final List<String> tagKeys = [for (final tag in tags) buildTagKey(tag)];

  late final String _titleKey = foldForSearch(title);

  /// Compares the names folded, then as written.
  int compareByName(RecipeEntry other) {
    final folded = _titleKey.compareTo(other._titleKey);
    return folded != 0 ? folded : title.compareTo(other.title);
  }

  /// Says whether a person liked or loved it.
  bool isLikedBy(String eaterId) => verdicts.any(
    (verdict) =>
        verdict.eaterId == eaterId &&
        (verdict.kind == VerdictKind.loved ||
            verdict.kind == VerdictKind.liked),
  );
}
