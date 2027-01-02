// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the repository of one kitchen's kept recipes.

@ProviderFor(recipeRepository)
final recipeRepositoryProvider = RecipeRepositoryFamily._();

/// Gives the repository of one kitchen's kept recipes.

final class RecipeRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecipeRepository>,
          RecipeRepository,
          FutureOr<RecipeRepository>
        >
    with $FutureModifier<RecipeRepository>, $FutureProvider<RecipeRepository> {
  /// Gives the repository of one kitchen's kept recipes.
  RecipeRepositoryProvider._({
    required RecipeRepositoryFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'recipeRepositoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeRepositoryHash();

  @override
  String toString() {
    return r'recipeRepositoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<RecipeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RecipeRepository> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return recipeRepository(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeRepositoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeRepositoryHash() => r'ac8493455eb6f43715b4df35f20fd118005575f3';

/// Gives the repository of one kitchen's kept recipes.

final class RecipeRepositoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<RecipeRepository>, Kitchen> {
  RecipeRepositoryFamily._()
    : super(
        retry: null,
        name: r'recipeRepositoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives the repository of one kitchen's kept recipes.

  RecipeRepositoryProvider call(Kitchen kitchen) =>
      RecipeRepositoryProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'recipeRepositoryProvider';
}
