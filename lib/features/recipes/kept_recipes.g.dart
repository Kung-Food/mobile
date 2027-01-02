// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kept_recipes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives a kitchen's kept recipes, in no order.

@ProviderFor(keptRecipes)
final keptRecipesProvider = KeptRecipesFamily._();

/// Gives a kitchen's kept recipes, in no order.

final class KeptRecipesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecipeEntry>>,
          List<RecipeEntry>,
          Stream<List<RecipeEntry>>
        >
    with
        $FutureModifier<List<RecipeEntry>>,
        $StreamProvider<List<RecipeEntry>> {
  /// Gives a kitchen's kept recipes, in no order.
  KeptRecipesProvider._({
    required KeptRecipesFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'keptRecipesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptRecipesHash();

  @override
  String toString() {
    return r'keptRecipesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<RecipeEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecipeEntry>> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return keptRecipes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptRecipesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptRecipesHash() => r'9ed9307188e6a56b761ce2e56cfc6c127a7ef680';

/// Gives a kitchen's kept recipes, in no order.

final class KeptRecipesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RecipeEntry>>, Kitchen> {
  KeptRecipesFamily._()
    : super(
        retry: null,
        name: r'keptRecipesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives a kitchen's kept recipes, in no order.

  KeptRecipesProvider call(Kitchen kitchen) =>
      KeptRecipesProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'keptRecipesProvider';
}

@ProviderFor(keptCookbooks)
final keptCookbooksProvider = KeptCookbooksFamily._();

final class KeptCookbooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CookbookEntry>>,
          List<CookbookEntry>,
          Stream<List<CookbookEntry>>
        >
    with
        $FutureModifier<List<CookbookEntry>>,
        $StreamProvider<List<CookbookEntry>> {
  KeptCookbooksProvider._({
    required KeptCookbooksFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'keptCookbooksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptCookbooksHash();

  @override
  String toString() {
    return r'keptCookbooksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CookbookEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CookbookEntry>> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return keptCookbooks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptCookbooksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptCookbooksHash() => r'dde3c4d21476f57ed1f0b57c7f43ea2db171120c';

final class KeptCookbooksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<CookbookEntry>>, Kitchen> {
  KeptCookbooksFamily._()
    : super(
        retry: null,
        name: r'keptCookbooksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  KeptCookbooksProvider call(Kitchen kitchen) =>
      KeptCookbooksProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'keptCookbooksProvider';
}

@ProviderFor(copyProgress)
final copyProgressProvider = CopyProgressFamily._();

final class CopyProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<CopyProgress>,
          CopyProgress,
          Stream<CopyProgress>
        >
    with $FutureModifier<CopyProgress>, $StreamProvider<CopyProgress> {
  CopyProgressProvider._({
    required CopyProgressFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'copyProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$copyProgressHash();

  @override
  String toString() {
    return r'copyProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<CopyProgress> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CopyProgress> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return copyProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CopyProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$copyProgressHash() => r'c5b98b35677a002b0e58a88ad2063530a8d71a23';

final class CopyProgressFamily extends $Family
    with $FunctionalFamilyOverride<Stream<CopyProgress>, Kitchen> {
  CopyProgressFamily._()
    : super(
        retry: null,
        name: r'copyProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CopyProgressProvider call(Kitchen kitchen) =>
      CopyProgressProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'copyProgressProvider';
}

@ProviderFor(keptOrder)
final keptOrderProvider = KeptOrderFamily._();

final class KeptOrderProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecipeOrder>,
          RecipeOrder,
          Stream<RecipeOrder>
        >
    with $FutureModifier<RecipeOrder>, $StreamProvider<RecipeOrder> {
  KeptOrderProvider._({
    required KeptOrderFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'keptOrderProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptOrderHash();

  @override
  String toString() {
    return r'keptOrderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<RecipeOrder> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<RecipeOrder> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return keptOrder(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptOrderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptOrderHash() => r'9a2fc7adcd1bc13f624ef523a53ad06fcd4b43a2';

final class KeptOrderFamily extends $Family
    with $FunctionalFamilyOverride<Stream<RecipeOrder>, Kitchen> {
  KeptOrderFamily._()
    : super(
        retry: null,
        name: r'keptOrderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  KeptOrderProvider call(Kitchen kitchen) =>
      KeptOrderProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'keptOrderProvider';
}

/// Gives the list photo of one version of a recipe's, null while it is not on
/// the phone.

@ProviderFor(keptPhoto)
final keptPhotoProvider = KeptPhotoFamily._();

/// Gives the list photo of one version of a recipe's, null while it is not on
/// the phone.

final class KeptPhotoProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          Stream<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $StreamProvider<Uint8List?> {
  /// Gives the list photo of one version of a recipe's, null while it is not on
  /// the phone.
  KeptPhotoProvider._({
    required KeptPhotoFamily super.from,
    required (Kitchen, String, String) super.argument,
  }) : super(
         retry: null,
         name: r'keptPhotoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptPhotoHash();

  @override
  String toString() {
    return r'keptPhotoProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Uint8List?> create(Ref ref) {
    final argument = this.argument as (Kitchen, String, String);
    return keptPhoto(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptPhotoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptPhotoHash() => r'6ba807c795e8ab3e298f9baebde453cd1d0c3e07';

/// Gives the list photo of one version of a recipe's, null while it is not on
/// the phone.

final class KeptPhotoFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<Uint8List?>,
          (Kitchen, String, String)
        > {
  KeptPhotoFamily._()
    : super(
        retry: null,
        name: r'keptPhotoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives the list photo of one version of a recipe's, null while it is not on
  /// the phone.

  KeptPhotoProvider call(Kitchen kitchen, String recipeId, String version) =>
      KeptPhotoProvider._(argument: (kitchen, recipeId, version), from: this);

  @override
  String toString() => r'keptPhotoProvider';
}

@ProviderFor(syncStatus)
final syncStatusProvider = SyncStatusFamily._();

final class SyncStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SyncStatus>,
          SyncStatus,
          Stream<SyncStatus>
        >
    with $FutureModifier<SyncStatus>, $StreamProvider<SyncStatus> {
  SyncStatusProvider._({
    required SyncStatusFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'syncStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$syncStatusHash();

  @override
  String toString() {
    return r'syncStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SyncStatus> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncStatus> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return syncStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SyncStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$syncStatusHash() => r'e31a05196fea641e14bc3322462fa3db44127587';

final class SyncStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SyncStatus>, Kitchen> {
  SyncStatusFamily._()
    : super(
        retry: null,
        name: r'syncStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SyncStatusProvider call(Kitchen kitchen) =>
      SyncStatusProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'syncStatusProvider';
}
