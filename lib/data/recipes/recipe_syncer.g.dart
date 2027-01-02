// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_syncer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the one syncer of recipes.

@ProviderFor(recipeSyncer)
final recipeSyncerProvider = RecipeSyncerProvider._();

/// Gives the one syncer of recipes.

final class RecipeSyncerProvider
    extends $FunctionalProvider<RecipeSyncer, RecipeSyncer, RecipeSyncer>
    with $Provider<RecipeSyncer> {
  /// Gives the one syncer of recipes.
  RecipeSyncerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeSyncerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeSyncerHash();

  @$internal
  @override
  $ProviderElement<RecipeSyncer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeSyncer create(Ref ref) {
    return recipeSyncer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeSyncer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeSyncer>(value),
    );
  }
}

String _$recipeSyncerHash() => r'7387191007e21fddfbf14870b5c2e4738608e22e';
