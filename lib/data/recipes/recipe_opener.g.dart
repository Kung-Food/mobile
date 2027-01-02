// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_opener.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the one opener of recipes.

@ProviderFor(recipeOpener)
final recipeOpenerProvider = RecipeOpenerProvider._();

/// Gives the one opener of recipes.

final class RecipeOpenerProvider
    extends $FunctionalProvider<RecipeOpener, RecipeOpener, RecipeOpener>
    with $Provider<RecipeOpener> {
  /// Gives the one opener of recipes.
  RecipeOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeOpenerHash();

  @$internal
  @override
  $ProviderElement<RecipeOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeOpener create(Ref ref) {
    return recipeOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeOpener>(value),
    );
  }
}

String _$recipeOpenerHash() => r'f7192dbae243fdaf8f4037721e4f0ba7ba2625ae';
