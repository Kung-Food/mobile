// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_http_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the client on the phone's own network libraries.

@ProviderFor(phoneHttpClient)
final phoneHttpClientProvider = PhoneHttpClientProvider._();

/// Gives the client on the phone's own network libraries.

final class PhoneHttpClientProvider
    extends $FunctionalProvider<http.Client, http.Client, http.Client>
    with $Provider<http.Client> {
  /// Gives the client on the phone's own network libraries.
  PhoneHttpClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'phoneHttpClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$phoneHttpClientHash();

  @$internal
  @override
  $ProviderElement<http.Client> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  http.Client create(Ref ref) {
    return phoneHttpClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(http.Client value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<http.Client>(value),
    );
  }
}

String _$phoneHttpClientHash() => r'7e41315391febd1350dc095e6a9a055510fead80';
