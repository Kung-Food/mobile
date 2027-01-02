// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_dao.dart';

// ignore_for_file: type=lint
mixin _$RecipeDaoMixin on DatabaseAccessor<KitchenDatabase> {
  $RecipeCopiesTable get recipeCopies => attachedDatabase.recipeCopies;
  $RecipeLinesTable get recipeLines => attachedDatabase.recipeLines;
  $RecipePhotosTable get recipePhotos => attachedDatabase.recipePhotos;
  $LargePhotosTable get largePhotos => attachedDatabase.largePhotos;
  $CookbookCopiesTable get cookbookCopies => attachedDatabase.cookbookCopies;
  $RecipeSyncsTable get recipeSyncs => attachedDatabase.recipeSyncs;
  $ListChoicesTable get listChoices => attachedDatabase.listChoices;
  RecipeDaoManager get managers => RecipeDaoManager(this);
}

class RecipeDaoManager {
  final _$RecipeDaoMixin _db;
  RecipeDaoManager(this._db);
  $$RecipeCopiesTableTableManager get recipeCopies =>
      $$RecipeCopiesTableTableManager(_db.attachedDatabase, _db.recipeCopies);
  $$RecipeLinesTableTableManager get recipeLines =>
      $$RecipeLinesTableTableManager(_db.attachedDatabase, _db.recipeLines);
  $$RecipePhotosTableTableManager get recipePhotos =>
      $$RecipePhotosTableTableManager(_db.attachedDatabase, _db.recipePhotos);
  $$LargePhotosTableTableManager get largePhotos =>
      $$LargePhotosTableTableManager(_db.attachedDatabase, _db.largePhotos);
  $$CookbookCopiesTableTableManager get cookbookCopies =>
      $$CookbookCopiesTableTableManager(
        _db.attachedDatabase,
        _db.cookbookCopies,
      );
  $$RecipeSyncsTableTableManager get recipeSyncs =>
      $$RecipeSyncsTableTableManager(_db.attachedDatabase, _db.recipeSyncs);
  $$ListChoicesTableTableManager get listChoices =>
      $$ListChoicesTableTableManager(_db.attachedDatabase, _db.listChoices);
}
