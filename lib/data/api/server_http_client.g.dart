// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_http_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the client that the app asks every server with.

@ProviderFor(serverHttpClient)
final serverHttpClientProvider = ServerHttpClientProvider._();

/// Gives the client that the app asks every server with.

final class ServerHttpClientProvider
    extends
        $FunctionalProvider<
          ServerHttpClient,
          ServerHttpClient,
          ServerHttpClient
        >
    with $Provider<ServerHttpClient> {
  /// Gives the client that the app asks every server with.
  ServerHttpClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverHttpClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverHttpClientHash();

  @$internal
  @override
  $ProviderElement<ServerHttpClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ServerHttpClient create(Ref ref) {
    return serverHttpClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerHttpClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerHttpClient>(value),
    );
  }
}

String _$serverHttpClientHash() => r'052b2be592cda83b0d48781112b2c6cd7d2af421';
