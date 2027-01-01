// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_list.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the accounts and kitchens of this phone, and each change of them.

@ProviderFor(kitchenList)
final kitchenListProvider = KitchenListProvider._();

/// Gives the accounts and kitchens of this phone, and each change of them.

final class KitchenListProvider
    extends
        $FunctionalProvider<
          AsyncValue<KitchenList>,
          KitchenList,
          Stream<KitchenList>
        >
    with $FutureModifier<KitchenList>, $StreamProvider<KitchenList> {
  /// Gives the accounts and kitchens of this phone, and each change of them.
  KitchenListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenListHash();

  @$internal
  @override
  $StreamProviderElement<KitchenList> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<KitchenList> create(Ref ref) {
    return kitchenList(ref);
  }
}

String _$kitchenListHash() => r'7cf9fbe7ff165fb3f86fe2cdb3b34e4dcd173914';
