import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kitchen_list.g.dart';

/// Gives the accounts and kitchens of this phone, and each change of them.
@riverpod
Stream<KitchenList> kitchenList(Ref ref) =>
    ref.watch(kitchenRepositoryProvider).watchKitchens();
