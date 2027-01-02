import 'dart:async';

import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/sync_outcome.dart';
import 'package:kung_food/features/shared/cooking_words.dart';
import 'package:kung_food/features/shared/photo_fetching.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Syncs a kitchen as a person asks, with [isRepair] mending its database. A
/// sync that threw kept nothing.
Future<SyncOutcome> syncByHand(
  RecipeSyncer syncer,
  Kitchen kitchen, {
  bool isRepair = false,
}) async {
  try {
    return await (isRepair
        ? syncer.repairKitchen(kitchen)
        : syncer.syncKitchen(kitchen));
  } on Object {
    return const SyncNotKept();
  } finally {
    unawaited(fetchPhotosAndReport(syncer));
  }
}

/// Syncs a kitchen at a pull, and says when that failed.
Future<void> pullKitchen({
  required RecipeSyncer syncer,
  required KitchenRepository kitchens,
  required AppToasts toasts,
  required Kitchen kitchen,
}) async {
  final outcome = await syncByHand(syncer, kitchen);
  if (describeSyncFailure(outcome) case final words?) toasts.fail(words);
  // It may be refused because the person has left the household.
  if (outcome is SyncRefused) {
    try {
      await kitchens.refreshServers();
    } on Object {
      toasts.fail(AppToasts.didNotWork);
    }
  }
}
