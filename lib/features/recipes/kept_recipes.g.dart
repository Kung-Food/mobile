// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kept_recipes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives a kitchen's copy of the recipes.

@ProviderFor(keptCopy)
final keptCopyProvider = KeptCopyFamily._();

/// Gives a kitchen's copy of the recipes.

final class KeptCopyProvider
    extends
        $FunctionalProvider<AsyncValue<KeptCopy>, KeptCopy, Stream<KeptCopy>>
    with $FutureModifier<KeptCopy>, $StreamProvider<KeptCopy> {
  /// Gives a kitchen's copy of the recipes.
  KeptCopyProvider._({
    required KeptCopyFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'keptCopyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptCopyHash();

  @override
  String toString() {
    return r'keptCopyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<KeptCopy> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<KeptCopy> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return keptCopy(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptCopyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptCopyHash() => r'ca9b8c57f7848044796d50cd1ba4682f4add6767';

/// Gives a kitchen's copy of the recipes.

final class KeptCopyFamily extends $Family
    with $FunctionalFamilyOverride<Stream<KeptCopy>, Kitchen> {
  KeptCopyFamily._()
    : super(
        retry: null,
        name: r'keptCopyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives a kitchen's copy of the recipes.

  KeptCopyProvider call(Kitchen kitchen) =>
      KeptCopyProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'keptCopyProvider';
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
