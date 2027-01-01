import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/sign_out_outcome.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kitchen_actions.g.dart';

/// What a person does with kitchens.
@riverpod
class KitchenActions extends _$KitchenActions {
  @override
  void build() {}

  Future<void> openKitchen(Kitchen kitchen) {
    final repository = ref.read(kitchenRepositoryProvider);
    return repository.openKitchen(kitchen);
  }

  Future<SignOutOutcome> signOut(ServerAddress server, String accountId) {
    final repository = ref.read(kitchenRepositoryProvider);
    return repository.signOut(server, accountId);
  }
}
