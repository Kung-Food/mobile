import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'signing_in.g.dart';

/// What a person does to sign in.
@riverpod
class SigningIn extends _$SigningIn {
  @override
  void build() {}

  /// Signs in to the server of a typed address.
  Future<ConnectOutcome> connect(
    String typed, {
    required bool Function() isWanted,
  }) {
    final repository = ref.read(signInRepositoryProvider);
    return repository.connect(typed, isWanted: isWanted);
  }

  /// Signs in again to a server that is listed.
  Future<ConnectOutcome> connectTo(
    ServerAddress server, {
    required bool Function() isWanted,
  }) {
    final repository = ref.read(signInRepositoryProvider);
    return repository.connectTo(server, isWanted: isWanted);
  }
}
