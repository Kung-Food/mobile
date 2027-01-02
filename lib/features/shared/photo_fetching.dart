import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/features/shared/failure_report.dart';

/// Fetches the photos that are not kept. A failure is reported and shown
/// nowhere, as the recipes are in.
Future<void> fetchPhotosAndReport(RecipeSyncer syncer) =>
    reportFailure(syncer.fetchPhotos(), doing: 'while fetching the photos');
