import 'package:flutter/widgets.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';

/// Fetches the photos that are not kept. A failure is reported and shown
/// nowhere, as the recipes are in.
Future<void> fetchPhotosAndReport(RecipeSyncer syncer) async {
  try {
    await syncer.fetchPhotos();
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'kung_food',
        context: ErrorDescription('while fetching the photos'),
      ),
    );
  }
}
