// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_options.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(householdTags)
final householdTagsProvider = HouseholdTagsFamily._();

final class HouseholdTagsProvider
    extends $FunctionalProvider<List<TagCount>, List<TagCount>, List<TagCount>>
    with $Provider<List<TagCount>> {
  HouseholdTagsProvider._({
    required HouseholdTagsFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'householdTagsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$householdTagsHash();

  @override
  String toString() {
    return r'householdTagsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<TagCount>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<TagCount> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return householdTags(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TagCount> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TagCount>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HouseholdTagsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$householdTagsHash() => r'1a4fed5adb50249496e48442d345bbc821656d16';

final class HouseholdTagsFamily extends $Family
    with $FunctionalFamilyOverride<List<TagCount>, Kitchen> {
  HouseholdTagsFamily._()
    : super(
        retry: null,
        name: r'householdTagsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HouseholdTagsProvider call(Kitchen kitchen) =>
      HouseholdTagsProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'householdTagsProvider';
}

@ProviderFor(filterOptions)
final filterOptionsProvider = FilterOptionsFamily._();

final class FilterOptionsProvider
    extends $FunctionalProvider<FilterOptions, FilterOptions, FilterOptions>
    with $Provider<FilterOptions> {
  FilterOptionsProvider._({
    required FilterOptionsFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'filterOptionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filterOptionsHash();

  @override
  String toString() {
    return r'filterOptionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<FilterOptions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FilterOptions create(Ref ref) {
    final argument = this.argument as Kitchen;
    return filterOptions(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FilterOptions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FilterOptions>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FilterOptionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filterOptionsHash() => r'3f07ae3814ca0251453c7728945fd5ef8d8516b6';

final class FilterOptionsFamily extends $Family
    with $FunctionalFamilyOverride<FilterOptions, Kitchen> {
  FilterOptionsFamily._()
    : super(
        retry: null,
        name: r'filterOptionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FilterOptionsProvider call(Kitchen kitchen) =>
      FilterOptionsProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'filterOptionsProvider';
}
