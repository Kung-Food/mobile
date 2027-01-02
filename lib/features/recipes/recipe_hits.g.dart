// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_hits.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives what the typed text finds, with the text it is the answer to. The
/// hits are null with no search.

@ProviderFor(recipeHits)
final recipeHitsProvider = RecipeHitsFamily._();

/// Gives what the typed text finds, with the text it is the answer to. The
/// hits are null with no search.

final class RecipeHitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<({List<SearchHit>? hits, String term})>,
          ({List<SearchHit>? hits, String term}),
          Stream<({List<SearchHit>? hits, String term})>
        >
    with
        $FutureModifier<({List<SearchHit>? hits, String term})>,
        $StreamProvider<({List<SearchHit>? hits, String term})> {
  /// Gives what the typed text finds, with the text it is the answer to. The
  /// hits are null with no search.
  RecipeHitsProvider._({
    required RecipeHitsFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'recipeHitsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeHitsHash();

  @override
  String toString() {
    return r'recipeHitsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<({List<SearchHit>? hits, String term})> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<({List<SearchHit>? hits, String term})> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return recipeHits(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeHitsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeHitsHash() => r'03ad9465dceb15b7d9abfaba2253c3a454befc15';

/// Gives what the typed text finds, with the text it is the answer to. The
/// hits are null with no search.

final class RecipeHitsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<({List<SearchHit>? hits, String term})>,
          Kitchen
        > {
  RecipeHitsFamily._()
    : super(
        retry: null,
        name: r'recipeHitsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives what the typed text finds, with the text it is the answer to. The
  /// hits are null with no search.

  RecipeHitsProvider call(Kitchen kitchen) =>
      RecipeHitsProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'recipeHitsProvider';
}
