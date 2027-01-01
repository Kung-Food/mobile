// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_app_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the app's private files.

@ProviderFor(appFiles)
final appFilesProvider = AppFilesProvider._();

/// Gives the app's private files.

final class AppFilesProvider
    extends $FunctionalProvider<AppFiles, AppFiles, AppFiles>
    with $Provider<AppFiles> {
  /// Gives the app's private files.
  AppFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appFilesHash();

  @$internal
  @override
  $ProviderElement<AppFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppFiles create(Ref ref) {
    return appFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppFiles>(value),
    );
  }
}

String _$appFilesHash() => r'c827c85b7c95aa37a603eb11ab69d0defc24e893';
