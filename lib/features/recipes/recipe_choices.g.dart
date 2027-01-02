// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_choices.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the search, filters and sort of a kitchen's list while it is open.

@ProviderFor(RecipeChoices)
final recipeChoicesProvider = RecipeChoicesFamily._();

/// Holds the search, filters and sort of a kitchen's list while it is open.
final class RecipeChoicesProvider
    extends $NotifierProvider<RecipeChoices, RecipeChoice> {
  /// Holds the search, filters and sort of a kitchen's list while it is open.
  RecipeChoicesProvider._({
    required RecipeChoicesFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'recipeChoicesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeChoicesHash();

  @override
  String toString() {
    return r'recipeChoicesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipeChoices create() => RecipeChoices();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeChoice>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeChoicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeChoicesHash() => r'58911b9b25f26018ba6e687e4ab679b2460e7f2b';

/// Holds the search, filters and sort of a kitchen's list while it is open.

final class RecipeChoicesFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeChoices,
          RecipeChoice,
          RecipeChoice,
          RecipeChoice,
          Kitchen
        > {
  RecipeChoicesFamily._()
    : super(
        retry: null,
        name: r'recipeChoicesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the search, filters and sort of a kitchen's list while it is open.

  RecipeChoicesProvider call(Kitchen kitchen) =>
      RecipeChoicesProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'recipeChoicesProvider';
}

/// Holds the search, filters and sort of a kitchen's list while it is open.

abstract class _$RecipeChoices extends $Notifier<RecipeChoice> {
  late final _$args = ref.$arg as Kitchen;
  Kitchen get kitchen => _$args;

  RecipeChoice build(Kitchen kitchen);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeChoice, RecipeChoice>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeChoice, RecipeChoice>,
              RecipeChoice,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
