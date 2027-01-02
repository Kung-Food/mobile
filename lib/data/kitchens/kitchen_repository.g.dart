// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the repository of servers, accounts and kitchens.

@ProviderFor(kitchenRepository)
final kitchenRepositoryProvider = KitchenRepositoryProvider._();

/// Gives the repository of servers, accounts and kitchens.

final class KitchenRepositoryProvider
    extends
        $FunctionalProvider<
          KitchenRepository,
          KitchenRepository,
          KitchenRepository
        >
    with $Provider<KitchenRepository> {
  /// Gives the repository of servers, accounts and kitchens.
  KitchenRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenRepositoryHash();

  @$internal
  @override
  $ProviderElement<KitchenRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  KitchenRepository create(Ref ref) {
    return kitchenRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KitchenRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KitchenRepository>(value),
    );
  }
}

String _$kitchenRepositoryHash() => r'0d1b875b50be4bbe205aba5078583a37c8865799';
