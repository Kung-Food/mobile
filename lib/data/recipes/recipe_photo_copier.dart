import 'dart:typed_data';

import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/read_kept_body.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/database/kitchen_database.dart';
import 'package:kung_food/data/recipes/write_if_wanted.dart';

/// Fetches photos of one kitchen's recipes, and has them written while they
/// are still their recipes'.
class RecipePhotoCopier {
  RecipePhotoCopier({
    required this._database,
    required this._api,
    required this._household,
    required this._isWanted,
  });

  final KitchenDatabase _database;
  final Api _api;
  final String _household;

  /// Says whether the kitchen is still to be synced. Asked within the write.
  final Future<bool> Function() _isWanted;

  /// Reads a kept list item, or gives null for one this app cannot read.
  static RecipeListItem? readItem(String listing) =>
      readKeptBody(listing, RecipeListItem.fromJson);

  /// Chooses the first size of a ready photo of at least [smallestEdge], or
  /// else the last. Gives null for no photo to fetch.
  static ({String version, int edge})? choosePhoto(
    RecipePhotoDetail? photo,
    int smallestEdge,
  ) {
    if (photo == null ||
        photo.state != PhotoState.ready ||
        photo.variants.isEmpty) {
      return null;
    }
    final variant = photo.variants.firstWhere(
      (variant) => variant.edge >= smallestEdge,
      orElse: () => photo.variants.last,
    );
    return (version: photo.version, edge: variant.edge);
  }

  /// Fetches one size of a photo and passes it to [write], in one transaction,
  /// when it is a WebP and still of its recipe. Answers false when the kitchen
  /// is no longer wanted.
  Future<ServerAnswer<bool>> copyPhoto(
    String recipe, {
    required String version,
    required int edge,
    required Future<void> Function(Uint8List bytes) write,
  }) async {
    final answer = await askServer(
      () => _api.recipePhotos.getRecipePhotoImage(
        householdId: _household,
        recipeId: recipe,
        variant: '$edge.webp',
        v: version,
      ),
    );
    switch (answer) {
      case Answered(:final value):
        // Such as the sign-in page of a Wi-Fi.
        if (!_isWebp(value)) return const Answered(true);
        final isWritten = await writeIfWanted(_database, _isWanted, () async {
          final listing = await _database.recipeDao.readListing(
            _household,
            recipe,
          );
          if (listing != null && readItem(listing)?.photo?.version == version) {
            await write(Uint8List.fromList(value));
          }
          return true;
        });
        return Answered(isWritten != null);
      case Refused(:final problem):
        return Refused(problem);
      case NotReached(:final isCertificateUntrusted):
        return NotReached(isCertificateUntrusted: isCertificateUntrusted);
      case NotUnderstood(:final reason):
        return NotUnderstood(reason);
    }
  }

  bool _isWebp(List<int> bytes) =>
      bytes.length > 12 &&
      String.fromCharCodes(bytes, 0, 4) == 'RIFF' &&
      String.fromCharCodes(bytes, 8, 12) == 'WEBP';
}
