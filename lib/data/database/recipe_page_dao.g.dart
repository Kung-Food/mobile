// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_page_dao.dart';

// ignore_for_file: type=lint
mixin _$RecipePageDaoMixin on DatabaseAccessor<KitchenDatabase> {
  $RecipeCopiesTable get recipeCopies => attachedDatabase.recipeCopies;
  $CookbookCopiesTable get cookbookCopies => attachedDatabase.cookbookCopies;
  $ListChoicesTable get listChoices => attachedDatabase.listChoices;
  $RecipeChoicesTable get recipeChoices => attachedDatabase.recipeChoices;
  $LargePhotosTable get largePhotos => attachedDatabase.largePhotos;
  $RecipeSyncsTable get recipeSyncs => attachedDatabase.recipeSyncs;
  RecipePageDaoManager get managers => RecipePageDaoManager(this);
}

class RecipePageDaoManager {
  final _$RecipePageDaoMixin _db;
  RecipePageDaoManager(this._db);
  $$RecipeCopiesTableTableManager get recipeCopies =>
      $$RecipeCopiesTableTableManager(_db.attachedDatabase, _db.recipeCopies);
  $$CookbookCopiesTableTableManager get cookbookCopies =>
      $$CookbookCopiesTableTableManager(
        _db.attachedDatabase,
        _db.cookbookCopies,
      );
  $$ListChoicesTableTableManager get listChoices =>
      $$ListChoicesTableTableManager(_db.attachedDatabase, _db.listChoices);
  $$RecipeChoicesTableTableManager get recipeChoices =>
      $$RecipeChoicesTableTableManager(_db.attachedDatabase, _db.recipeChoices);
  $$LargePhotosTableTableManager get largePhotos =>
      $$LargePhotosTableTableManager(_db.attachedDatabase, _db.largePhotos);
  $$RecipeSyncsTableTableManager get recipeSyncs =>
      $$RecipeSyncsTableTableManager(_db.attachedDatabase, _db.recipeSyncs);
}
