// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_database.dart';

// ignore_for_file: type=lint
class $RecipeCopiesTable extends RecipeCopies
    with TableInfo<$RecipeCopiesTable, RecipeCopyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeCopiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stampMeta = const VerificationMeta('stamp');
  @override
  late final GeneratedColumn<String> stamp = GeneratedColumn<String>(
    'stamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listingMeta = const VerificationMeta(
    'listing',
  );
  @override
  late final GeneratedColumn<String> listing = GeneratedColumn<String>(
    'listing',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [household, id, stamp, listing, recipe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_copies';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeCopyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('stamp')) {
      context.handle(
        _stampMeta,
        stamp.isAcceptableOrUnknown(data['stamp']!, _stampMeta),
      );
    } else if (isInserting) {
      context.missing(_stampMeta);
    }
    if (data.containsKey('listing')) {
      context.handle(
        _listingMeta,
        listing.isAcceptableOrUnknown(data['listing']!, _listingMeta),
      );
    } else if (isInserting) {
      context.missing(_listingMeta);
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, id};
  @override
  RecipeCopyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeCopyRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      stamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stamp'],
      )!,
      listing: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      )!,
    );
  }

  @override
  $RecipeCopiesTable createAlias(String alias) {
    return $RecipeCopiesTable(attachedDatabase, alias);
  }
}

class RecipeCopyRow extends DataClass implements Insertable<RecipeCopyRow> {
  final String household;
  final String id;
  final String stamp;

  /// The recipe's item in the recipe list, as JSON.
  final String listing;

  /// What reading the recipe answers, as JSON.
  final String recipe;
  const RecipeCopyRow({
    required this.household,
    required this.id,
    required this.stamp,
    required this.listing,
    required this.recipe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['id'] = Variable<String>(id);
    map['stamp'] = Variable<String>(stamp);
    map['listing'] = Variable<String>(listing);
    map['recipe'] = Variable<String>(recipe);
    return map;
  }

  RecipeCopiesCompanion toCompanion(bool nullToAbsent) {
    return RecipeCopiesCompanion(
      household: Value(household),
      id: Value(id),
      stamp: Value(stamp),
      listing: Value(listing),
      recipe: Value(recipe),
    );
  }

  factory RecipeCopyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeCopyRow(
      household: serializer.fromJson<String>(json['household']),
      id: serializer.fromJson<String>(json['id']),
      stamp: serializer.fromJson<String>(json['stamp']),
      listing: serializer.fromJson<String>(json['listing']),
      recipe: serializer.fromJson<String>(json['recipe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'id': serializer.toJson<String>(id),
      'stamp': serializer.toJson<String>(stamp),
      'listing': serializer.toJson<String>(listing),
      'recipe': serializer.toJson<String>(recipe),
    };
  }

  RecipeCopyRow copyWith({
    String? household,
    String? id,
    String? stamp,
    String? listing,
    String? recipe,
  }) => RecipeCopyRow(
    household: household ?? this.household,
    id: id ?? this.id,
    stamp: stamp ?? this.stamp,
    listing: listing ?? this.listing,
    recipe: recipe ?? this.recipe,
  );
  RecipeCopyRow copyWithCompanion(RecipeCopiesCompanion data) {
    return RecipeCopyRow(
      household: data.household.present ? data.household.value : this.household,
      id: data.id.present ? data.id.value : this.id,
      stamp: data.stamp.present ? data.stamp.value : this.stamp,
      listing: data.listing.present ? data.listing.value : this.listing,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeCopyRow(')
          ..write('household: $household, ')
          ..write('id: $id, ')
          ..write('stamp: $stamp, ')
          ..write('listing: $listing, ')
          ..write('recipe: $recipe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(household, id, stamp, listing, recipe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeCopyRow &&
          other.household == this.household &&
          other.id == this.id &&
          other.stamp == this.stamp &&
          other.listing == this.listing &&
          other.recipe == this.recipe);
}

class RecipeCopiesCompanion extends UpdateCompanion<RecipeCopyRow> {
  final Value<String> household;
  final Value<String> id;
  final Value<String> stamp;
  final Value<String> listing;
  final Value<String> recipe;
  final Value<int> rowid;
  const RecipeCopiesCompanion({
    this.household = const Value.absent(),
    this.id = const Value.absent(),
    this.stamp = const Value.absent(),
    this.listing = const Value.absent(),
    this.recipe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeCopiesCompanion.insert({
    required String household,
    required String id,
    required String stamp,
    required String listing,
    required String recipe,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       id = Value(id),
       stamp = Value(stamp),
       listing = Value(listing),
       recipe = Value(recipe);
  static Insertable<RecipeCopyRow> custom({
    Expression<String>? household,
    Expression<String>? id,
    Expression<String>? stamp,
    Expression<String>? listing,
    Expression<String>? recipe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (id != null) 'id': id,
      if (stamp != null) 'stamp': stamp,
      if (listing != null) 'listing': listing,
      if (recipe != null) 'recipe': recipe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeCopiesCompanion copyWith({
    Value<String>? household,
    Value<String>? id,
    Value<String>? stamp,
    Value<String>? listing,
    Value<String>? recipe,
    Value<int>? rowid,
  }) {
    return RecipeCopiesCompanion(
      household: household ?? this.household,
      id: id ?? this.id,
      stamp: stamp ?? this.stamp,
      listing: listing ?? this.listing,
      recipe: recipe ?? this.recipe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (stamp.present) {
      map['stamp'] = Variable<String>(stamp.value);
    }
    if (listing.present) {
      map['listing'] = Variable<String>(listing.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeCopiesCompanion(')
          ..write('household: $household, ')
          ..write('id: $id, ')
          ..write('stamp: $stamp, ')
          ..write('listing: $listing, ')
          ..write('recipe: $recipe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeLinesTable extends RecipeLines
    with TableInfo<$RecipeLinesTable, RecipeLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foldedMeta = const VerificationMeta('folded');
  @override
  late final GeneratedColumn<String> folded = GeneratedColumn<String>(
    'folded',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    household,
    recipe,
    position,
    kind,
    content,
    folded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('folded')) {
      context.handle(
        _foldedMeta,
        folded.isAcceptableOrUnknown(data['folded']!, _foldedMeta),
      );
    } else if (isInserting) {
      context.missing(_foldedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, recipe, position};
  @override
  RecipeLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeLineRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      folded: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folded'],
      )!,
    );
  }

  @override
  $RecipeLinesTable createAlias(String alias) {
    return $RecipeLinesTable(attachedDatabase, alias);
  }
}

class RecipeLineRow extends DataClass implements Insertable<RecipeLineRow> {
  final String household;
  final String recipe;
  final int position;

  /// The name of a `MatchKind`.
  final String kind;
  final String content;
  final String folded;
  const RecipeLineRow({
    required this.household,
    required this.recipe,
    required this.position,
    required this.kind,
    required this.content,
    required this.folded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['recipe'] = Variable<String>(recipe);
    map['position'] = Variable<int>(position);
    map['kind'] = Variable<String>(kind);
    map['text'] = Variable<String>(content);
    map['folded'] = Variable<String>(folded);
    return map;
  }

  RecipeLinesCompanion toCompanion(bool nullToAbsent) {
    return RecipeLinesCompanion(
      household: Value(household),
      recipe: Value(recipe),
      position: Value(position),
      kind: Value(kind),
      content: Value(content),
      folded: Value(folded),
    );
  }

  factory RecipeLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeLineRow(
      household: serializer.fromJson<String>(json['household']),
      recipe: serializer.fromJson<String>(json['recipe']),
      position: serializer.fromJson<int>(json['position']),
      kind: serializer.fromJson<String>(json['kind']),
      content: serializer.fromJson<String>(json['content']),
      folded: serializer.fromJson<String>(json['folded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'recipe': serializer.toJson<String>(recipe),
      'position': serializer.toJson<int>(position),
      'kind': serializer.toJson<String>(kind),
      'content': serializer.toJson<String>(content),
      'folded': serializer.toJson<String>(folded),
    };
  }

  RecipeLineRow copyWith({
    String? household,
    String? recipe,
    int? position,
    String? kind,
    String? content,
    String? folded,
  }) => RecipeLineRow(
    household: household ?? this.household,
    recipe: recipe ?? this.recipe,
    position: position ?? this.position,
    kind: kind ?? this.kind,
    content: content ?? this.content,
    folded: folded ?? this.folded,
  );
  RecipeLineRow copyWithCompanion(RecipeLinesCompanion data) {
    return RecipeLineRow(
      household: data.household.present ? data.household.value : this.household,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
      position: data.position.present ? data.position.value : this.position,
      kind: data.kind.present ? data.kind.value : this.kind,
      content: data.content.present ? data.content.value : this.content,
      folded: data.folded.present ? data.folded.value : this.folded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLineRow(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('folded: $folded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(household, recipe, position, kind, content, folded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeLineRow &&
          other.household == this.household &&
          other.recipe == this.recipe &&
          other.position == this.position &&
          other.kind == this.kind &&
          other.content == this.content &&
          other.folded == this.folded);
}

class RecipeLinesCompanion extends UpdateCompanion<RecipeLineRow> {
  final Value<String> household;
  final Value<String> recipe;
  final Value<int> position;
  final Value<String> kind;
  final Value<String> content;
  final Value<String> folded;
  final Value<int> rowid;
  const RecipeLinesCompanion({
    this.household = const Value.absent(),
    this.recipe = const Value.absent(),
    this.position = const Value.absent(),
    this.kind = const Value.absent(),
    this.content = const Value.absent(),
    this.folded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeLinesCompanion.insert({
    required String household,
    required String recipe,
    required int position,
    required String kind,
    required String content,
    required String folded,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       recipe = Value(recipe),
       position = Value(position),
       kind = Value(kind),
       content = Value(content),
       folded = Value(folded);
  static Insertable<RecipeLineRow> custom({
    Expression<String>? household,
    Expression<String>? recipe,
    Expression<int>? position,
    Expression<String>? kind,
    Expression<String>? content,
    Expression<String>? folded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (recipe != null) 'recipe': recipe,
      if (position != null) 'position': position,
      if (kind != null) 'kind': kind,
      if (content != null) 'text': content,
      if (folded != null) 'folded': folded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeLinesCompanion copyWith({
    Value<String>? household,
    Value<String>? recipe,
    Value<int>? position,
    Value<String>? kind,
    Value<String>? content,
    Value<String>? folded,
    Value<int>? rowid,
  }) {
    return RecipeLinesCompanion(
      household: household ?? this.household,
      recipe: recipe ?? this.recipe,
      position: position ?? this.position,
      kind: kind ?? this.kind,
      content: content ?? this.content,
      folded: folded ?? this.folded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (folded.present) {
      map['folded'] = Variable<String>(folded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLinesCompanion(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('content: $content, ')
          ..write('folded: $folded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipePhotosTable extends RecipePhotos
    with TableInfo<$RecipePhotosTable, RecipePhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipePhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [household, recipe, version, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipePhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, recipe};
  @override
  RecipePhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipePhotoRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $RecipePhotosTable createAlias(String alias) {
    return $RecipePhotosTable(attachedDatabase, alias);
  }
}

class RecipePhotoRow extends DataClass implements Insertable<RecipePhotoRow> {
  final String household;
  final String recipe;
  final String version;
  final Uint8List bytes;
  const RecipePhotoRow({
    required this.household,
    required this.recipe,
    required this.version,
    required this.bytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['recipe'] = Variable<String>(recipe);
    map['version'] = Variable<String>(version);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  RecipePhotosCompanion toCompanion(bool nullToAbsent) {
    return RecipePhotosCompanion(
      household: Value(household),
      recipe: Value(recipe),
      version: Value(version),
      bytes: Value(bytes),
    );
  }

  factory RecipePhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipePhotoRow(
      household: serializer.fromJson<String>(json['household']),
      recipe: serializer.fromJson<String>(json['recipe']),
      version: serializer.fromJson<String>(json['version']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'recipe': serializer.toJson<String>(recipe),
      'version': serializer.toJson<String>(version),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  RecipePhotoRow copyWith({
    String? household,
    String? recipe,
    String? version,
    Uint8List? bytes,
  }) => RecipePhotoRow(
    household: household ?? this.household,
    recipe: recipe ?? this.recipe,
    version: version ?? this.version,
    bytes: bytes ?? this.bytes,
  );
  RecipePhotoRow copyWithCompanion(RecipePhotosCompanion data) {
    return RecipePhotoRow(
      household: data.household.present ? data.household.value : this.household,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
      version: data.version.present ? data.version.value : this.version,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipePhotoRow(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('version: $version, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(household, recipe, version, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipePhotoRow &&
          other.household == this.household &&
          other.recipe == this.recipe &&
          other.version == this.version &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class RecipePhotosCompanion extends UpdateCompanion<RecipePhotoRow> {
  final Value<String> household;
  final Value<String> recipe;
  final Value<String> version;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const RecipePhotosCompanion({
    this.household = const Value.absent(),
    this.recipe = const Value.absent(),
    this.version = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipePhotosCompanion.insert({
    required String household,
    required String recipe,
    required String version,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       recipe = Value(recipe),
       version = Value(version),
       bytes = Value(bytes);
  static Insertable<RecipePhotoRow> custom({
    Expression<String>? household,
    Expression<String>? recipe,
    Expression<String>? version,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (recipe != null) 'recipe': recipe,
      if (version != null) 'version': version,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipePhotosCompanion copyWith({
    Value<String>? household,
    Value<String>? recipe,
    Value<String>? version,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return RecipePhotosCompanion(
      household: household ?? this.household,
      recipe: recipe ?? this.recipe,
      version: version ?? this.version,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipePhotosCompanion(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('version: $version, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CookbookCopiesTable extends CookbookCopies
    with TableInfo<$CookbookCopiesTable, CookbookCopyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CookbookCopiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listingMeta = const VerificationMeta(
    'listing',
  );
  @override
  late final GeneratedColumn<String> listing = GeneratedColumn<String>(
    'listing',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [household, id, position, listing];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cookbook_copies';
  @override
  VerificationContext validateIntegrity(
    Insertable<CookbookCopyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('listing')) {
      context.handle(
        _listingMeta,
        listing.isAcceptableOrUnknown(data['listing']!, _listingMeta),
      );
    } else if (isInserting) {
      context.missing(_listingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, id};
  @override
  CookbookCopyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CookbookCopyRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      listing: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}listing'],
      )!,
    );
  }

  @override
  $CookbookCopiesTable createAlias(String alias) {
    return $CookbookCopiesTable(attachedDatabase, alias);
  }
}

class CookbookCopyRow extends DataClass implements Insertable<CookbookCopyRow> {
  final String household;
  final String id;
  final int position;
  final String listing;
  const CookbookCopyRow({
    required this.household,
    required this.id,
    required this.position,
    required this.listing,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['listing'] = Variable<String>(listing);
    return map;
  }

  CookbookCopiesCompanion toCompanion(bool nullToAbsent) {
    return CookbookCopiesCompanion(
      household: Value(household),
      id: Value(id),
      position: Value(position),
      listing: Value(listing),
    );
  }

  factory CookbookCopyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CookbookCopyRow(
      household: serializer.fromJson<String>(json['household']),
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      listing: serializer.fromJson<String>(json['listing']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'listing': serializer.toJson<String>(listing),
    };
  }

  CookbookCopyRow copyWith({
    String? household,
    String? id,
    int? position,
    String? listing,
  }) => CookbookCopyRow(
    household: household ?? this.household,
    id: id ?? this.id,
    position: position ?? this.position,
    listing: listing ?? this.listing,
  );
  CookbookCopyRow copyWithCompanion(CookbookCopiesCompanion data) {
    return CookbookCopyRow(
      household: data.household.present ? data.household.value : this.household,
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      listing: data.listing.present ? data.listing.value : this.listing,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CookbookCopyRow(')
          ..write('household: $household, ')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('listing: $listing')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(household, id, position, listing);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CookbookCopyRow &&
          other.household == this.household &&
          other.id == this.id &&
          other.position == this.position &&
          other.listing == this.listing);
}

class CookbookCopiesCompanion extends UpdateCompanion<CookbookCopyRow> {
  final Value<String> household;
  final Value<String> id;
  final Value<int> position;
  final Value<String> listing;
  final Value<int> rowid;
  const CookbookCopiesCompanion({
    this.household = const Value.absent(),
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.listing = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CookbookCopiesCompanion.insert({
    required String household,
    required String id,
    required int position,
    required String listing,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       id = Value(id),
       position = Value(position),
       listing = Value(listing);
  static Insertable<CookbookCopyRow> custom({
    Expression<String>? household,
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? listing,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (listing != null) 'listing': listing,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CookbookCopiesCompanion copyWith({
    Value<String>? household,
    Value<String>? id,
    Value<int>? position,
    Value<String>? listing,
    Value<int>? rowid,
  }) {
    return CookbookCopiesCompanion(
      household: household ?? this.household,
      id: id ?? this.id,
      position: position ?? this.position,
      listing: listing ?? this.listing,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (listing.present) {
      map['listing'] = Variable<String>(listing.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CookbookCopiesCompanion(')
          ..write('household: $household, ')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('listing: $listing, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeSyncsTable extends RecipeSyncs
    with TableInfo<$RecipeSyncsTable, RecipeSyncRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeSyncsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftOutMeta = const VerificationMeta(
    'leftOut',
  );
  @override
  late final GeneratedColumn<int> leftOut = GeneratedColumn<int>(
    'left_out',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appLevelMeta = const VerificationMeta(
    'appLevel',
  );
  @override
  late final GeneratedColumn<int> appLevel = GeneratedColumn<int>(
    'app_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    household,
    total,
    leftOut,
    syncedAt,
    appLevel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_syncs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeSyncRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('left_out')) {
      context.handle(
        _leftOutMeta,
        leftOut.isAcceptableOrUnknown(data['left_out']!, _leftOutMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('app_level')) {
      context.handle(
        _appLevelMeta,
        appLevel.isAcceptableOrUnknown(data['app_level']!, _appLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_appLevelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household};
  @override
  RecipeSyncRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeSyncRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      leftOut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_out'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      appLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_level'],
      )!,
    );
  }

  @override
  $RecipeSyncsTable createAlias(String alias) {
    return $RecipeSyncsTable(attachedDatabase, alias);
  }
}

class RecipeSyncRow extends DataClass implements Insertable<RecipeSyncRow> {
  final String household;

  /// How many recipes the server had at the last look.
  final int total;

  /// How many recipes the last sync left out, as not understood.
  final int leftOut;

  /// Null until the first whole sync.
  final DateTime? syncedAt;

  /// The app's API level that the copies are read for.
  final int appLevel;
  const RecipeSyncRow({
    required this.household,
    required this.total,
    required this.leftOut,
    this.syncedAt,
    required this.appLevel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['total'] = Variable<int>(total);
    map['left_out'] = Variable<int>(leftOut);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    map['app_level'] = Variable<int>(appLevel);
    return map;
  }

  RecipeSyncsCompanion toCompanion(bool nullToAbsent) {
    return RecipeSyncsCompanion(
      household: Value(household),
      total: Value(total),
      leftOut: Value(leftOut),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      appLevel: Value(appLevel),
    );
  }

  factory RecipeSyncRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeSyncRow(
      household: serializer.fromJson<String>(json['household']),
      total: serializer.fromJson<int>(json['total']),
      leftOut: serializer.fromJson<int>(json['leftOut']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      appLevel: serializer.fromJson<int>(json['appLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'total': serializer.toJson<int>(total),
      'leftOut': serializer.toJson<int>(leftOut),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'appLevel': serializer.toJson<int>(appLevel),
    };
  }

  RecipeSyncRow copyWith({
    String? household,
    int? total,
    int? leftOut,
    Value<DateTime?> syncedAt = const Value.absent(),
    int? appLevel,
  }) => RecipeSyncRow(
    household: household ?? this.household,
    total: total ?? this.total,
    leftOut: leftOut ?? this.leftOut,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    appLevel: appLevel ?? this.appLevel,
  );
  RecipeSyncRow copyWithCompanion(RecipeSyncsCompanion data) {
    return RecipeSyncRow(
      household: data.household.present ? data.household.value : this.household,
      total: data.total.present ? data.total.value : this.total,
      leftOut: data.leftOut.present ? data.leftOut.value : this.leftOut,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      appLevel: data.appLevel.present ? data.appLevel.value : this.appLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeSyncRow(')
          ..write('household: $household, ')
          ..write('total: $total, ')
          ..write('leftOut: $leftOut, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('appLevel: $appLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(household, total, leftOut, syncedAt, appLevel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeSyncRow &&
          other.household == this.household &&
          other.total == this.total &&
          other.leftOut == this.leftOut &&
          other.syncedAt == this.syncedAt &&
          other.appLevel == this.appLevel);
}

class RecipeSyncsCompanion extends UpdateCompanion<RecipeSyncRow> {
  final Value<String> household;
  final Value<int> total;
  final Value<int> leftOut;
  final Value<DateTime?> syncedAt;
  final Value<int> appLevel;
  final Value<int> rowid;
  const RecipeSyncsCompanion({
    this.household = const Value.absent(),
    this.total = const Value.absent(),
    this.leftOut = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.appLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeSyncsCompanion.insert({
    required String household,
    required int total,
    this.leftOut = const Value.absent(),
    this.syncedAt = const Value.absent(),
    required int appLevel,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       total = Value(total),
       appLevel = Value(appLevel);
  static Insertable<RecipeSyncRow> custom({
    Expression<String>? household,
    Expression<int>? total,
    Expression<int>? leftOut,
    Expression<DateTime>? syncedAt,
    Expression<int>? appLevel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (total != null) 'total': total,
      if (leftOut != null) 'left_out': leftOut,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (appLevel != null) 'app_level': appLevel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeSyncsCompanion copyWith({
    Value<String>? household,
    Value<int>? total,
    Value<int>? leftOut,
    Value<DateTime?>? syncedAt,
    Value<int>? appLevel,
    Value<int>? rowid,
  }) {
    return RecipeSyncsCompanion(
      household: household ?? this.household,
      total: total ?? this.total,
      leftOut: leftOut ?? this.leftOut,
      syncedAt: syncedAt ?? this.syncedAt,
      appLevel: appLevel ?? this.appLevel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (leftOut.present) {
      map['left_out'] = Variable<int>(leftOut.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (appLevel.present) {
      map['app_level'] = Variable<int>(appLevel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeSyncsCompanion(')
          ..write('household: $household, ')
          ..write('total: $total, ')
          ..write('leftOut: $leftOut, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('appLevel: $appLevel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListChoicesTable extends ListChoices
    with TableInfo<$ListChoicesTable, ListChoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeOrderMeta = const VerificationMeta(
    'recipeOrder',
  );
  @override
  late final GeneratedColumn<String> recipeOrder = GeneratedColumn<String>(
    'recipe_order',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountViewMeta = const VerificationMeta(
    'amountView',
  );
  @override
  late final GeneratedColumn<String> amountView = GeneratedColumn<String>(
    'amount_view',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [household, recipeOrder, amountView];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListChoiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('recipe_order')) {
      context.handle(
        _recipeOrderMeta,
        recipeOrder.isAcceptableOrUnknown(
          data['recipe_order']!,
          _recipeOrderMeta,
        ),
      );
    }
    if (data.containsKey('amount_view')) {
      context.handle(
        _amountViewMeta,
        amountView.isAcceptableOrUnknown(data['amount_view']!, _amountViewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household};
  @override
  ListChoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListChoiceRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      recipeOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_order'],
      ),
      amountView: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_view'],
      ),
    );
  }

  @override
  $ListChoicesTable createAlias(String alias) {
    return $ListChoicesTable(attachedDatabase, alias);
  }
}

class ListChoiceRow extends DataClass implements Insertable<ListChoiceRow> {
  final String household;

  /// Null is the default.
  final String? recipeOrder;

  /// The units chosen last, by the name of an `AmountView`; null until one is.
  final String? amountView;
  const ListChoiceRow({
    required this.household,
    this.recipeOrder,
    this.amountView,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    if (!nullToAbsent || recipeOrder != null) {
      map['recipe_order'] = Variable<String>(recipeOrder);
    }
    if (!nullToAbsent || amountView != null) {
      map['amount_view'] = Variable<String>(amountView);
    }
    return map;
  }

  ListChoicesCompanion toCompanion(bool nullToAbsent) {
    return ListChoicesCompanion(
      household: Value(household),
      recipeOrder: recipeOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeOrder),
      amountView: amountView == null && nullToAbsent
          ? const Value.absent()
          : Value(amountView),
    );
  }

  factory ListChoiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListChoiceRow(
      household: serializer.fromJson<String>(json['household']),
      recipeOrder: serializer.fromJson<String?>(json['recipeOrder']),
      amountView: serializer.fromJson<String?>(json['amountView']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'recipeOrder': serializer.toJson<String?>(recipeOrder),
      'amountView': serializer.toJson<String?>(amountView),
    };
  }

  ListChoiceRow copyWith({
    String? household,
    Value<String?> recipeOrder = const Value.absent(),
    Value<String?> amountView = const Value.absent(),
  }) => ListChoiceRow(
    household: household ?? this.household,
    recipeOrder: recipeOrder.present ? recipeOrder.value : this.recipeOrder,
    amountView: amountView.present ? amountView.value : this.amountView,
  );
  ListChoiceRow copyWithCompanion(ListChoicesCompanion data) {
    return ListChoiceRow(
      household: data.household.present ? data.household.value : this.household,
      recipeOrder: data.recipeOrder.present
          ? data.recipeOrder.value
          : this.recipeOrder,
      amountView: data.amountView.present
          ? data.amountView.value
          : this.amountView,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListChoiceRow(')
          ..write('household: $household, ')
          ..write('recipeOrder: $recipeOrder, ')
          ..write('amountView: $amountView')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(household, recipeOrder, amountView);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListChoiceRow &&
          other.household == this.household &&
          other.recipeOrder == this.recipeOrder &&
          other.amountView == this.amountView);
}

class ListChoicesCompanion extends UpdateCompanion<ListChoiceRow> {
  final Value<String> household;
  final Value<String?> recipeOrder;
  final Value<String?> amountView;
  final Value<int> rowid;
  const ListChoicesCompanion({
    this.household = const Value.absent(),
    this.recipeOrder = const Value.absent(),
    this.amountView = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListChoicesCompanion.insert({
    required String household,
    this.recipeOrder = const Value.absent(),
    this.amountView = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : household = Value(household);
  static Insertable<ListChoiceRow> custom({
    Expression<String>? household,
    Expression<String>? recipeOrder,
    Expression<String>? amountView,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (recipeOrder != null) 'recipe_order': recipeOrder,
      if (amountView != null) 'amount_view': amountView,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListChoicesCompanion copyWith({
    Value<String>? household,
    Value<String?>? recipeOrder,
    Value<String?>? amountView,
    Value<int>? rowid,
  }) {
    return ListChoicesCompanion(
      household: household ?? this.household,
      recipeOrder: recipeOrder ?? this.recipeOrder,
      amountView: amountView ?? this.amountView,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (recipeOrder.present) {
      map['recipe_order'] = Variable<String>(recipeOrder.value);
    }
    if (amountView.present) {
      map['amount_view'] = Variable<String>(amountView.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListChoicesCompanion(')
          ..write('household: $household, ')
          ..write('recipeOrder: $recipeOrder, ')
          ..write('amountView: $amountView, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeChoicesTable extends RecipeChoices
    with TableInfo<$RecipeChoicesTable, RecipeChoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<String> scale = GeneratedColumn<String>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewMeta = const VerificationMeta('view');
  @override
  late final GeneratedColumn<String> view = GeneratedColumn<String>(
    'view',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [household, recipe, scale, view];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeChoiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeMeta);
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    } else if (isInserting) {
      context.missing(_scaleMeta);
    }
    if (data.containsKey('view')) {
      context.handle(
        _viewMeta,
        view.isAcceptableOrUnknown(data['view']!, _viewMeta),
      );
    } else if (isInserting) {
      context.missing(_viewMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, recipe};
  @override
  RecipeChoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeChoiceRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scale'],
      )!,
      view: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}view'],
      )!,
    );
  }

  @override
  $RecipeChoicesTable createAlias(String alias) {
    return $RecipeChoicesTable(attachedDatabase, alias);
  }
}

class RecipeChoiceRow extends DataClass implements Insertable<RecipeChoiceRow> {
  final String household;
  final String recipe;

  /// A fraction, such as "3/2".
  final String scale;

  /// The name of an `AmountView`.
  final String view;
  const RecipeChoiceRow({
    required this.household,
    required this.recipe,
    required this.scale,
    required this.view,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['recipe'] = Variable<String>(recipe);
    map['scale'] = Variable<String>(scale);
    map['view'] = Variable<String>(view);
    return map;
  }

  RecipeChoicesCompanion toCompanion(bool nullToAbsent) {
    return RecipeChoicesCompanion(
      household: Value(household),
      recipe: Value(recipe),
      scale: Value(scale),
      view: Value(view),
    );
  }

  factory RecipeChoiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeChoiceRow(
      household: serializer.fromJson<String>(json['household']),
      recipe: serializer.fromJson<String>(json['recipe']),
      scale: serializer.fromJson<String>(json['scale']),
      view: serializer.fromJson<String>(json['view']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'recipe': serializer.toJson<String>(recipe),
      'scale': serializer.toJson<String>(scale),
      'view': serializer.toJson<String>(view),
    };
  }

  RecipeChoiceRow copyWith({
    String? household,
    String? recipe,
    String? scale,
    String? view,
  }) => RecipeChoiceRow(
    household: household ?? this.household,
    recipe: recipe ?? this.recipe,
    scale: scale ?? this.scale,
    view: view ?? this.view,
  );
  RecipeChoiceRow copyWithCompanion(RecipeChoicesCompanion data) {
    return RecipeChoiceRow(
      household: data.household.present ? data.household.value : this.household,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
      scale: data.scale.present ? data.scale.value : this.scale,
      view: data.view.present ? data.view.value : this.view,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeChoiceRow(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('scale: $scale, ')
          ..write('view: $view')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(household, recipe, scale, view);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeChoiceRow &&
          other.household == this.household &&
          other.recipe == this.recipe &&
          other.scale == this.scale &&
          other.view == this.view);
}

class RecipeChoicesCompanion extends UpdateCompanion<RecipeChoiceRow> {
  final Value<String> household;
  final Value<String> recipe;
  final Value<String> scale;
  final Value<String> view;
  final Value<int> rowid;
  const RecipeChoicesCompanion({
    this.household = const Value.absent(),
    this.recipe = const Value.absent(),
    this.scale = const Value.absent(),
    this.view = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeChoicesCompanion.insert({
    required String household,
    required String recipe,
    required String scale,
    required String view,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       recipe = Value(recipe),
       scale = Value(scale),
       view = Value(view);
  static Insertable<RecipeChoiceRow> custom({
    Expression<String>? household,
    Expression<String>? recipe,
    Expression<String>? scale,
    Expression<String>? view,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (recipe != null) 'recipe': recipe,
      if (scale != null) 'scale': scale,
      if (view != null) 'view': view,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeChoicesCompanion copyWith({
    Value<String>? household,
    Value<String>? recipe,
    Value<String>? scale,
    Value<String>? view,
    Value<int>? rowid,
  }) {
    return RecipeChoicesCompanion(
      household: household ?? this.household,
      recipe: recipe ?? this.recipe,
      scale: scale ?? this.scale,
      view: view ?? this.view,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (scale.present) {
      map['scale'] = Variable<String>(scale.value);
    }
    if (view.present) {
      map['view'] = Variable<String>(view.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeChoicesCompanion(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('scale: $scale, ')
          ..write('view: $view, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LargePhotosTable extends LargePhotos
    with TableInfo<$LargePhotosTable, LargePhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LargePhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _householdMeta = const VerificationMeta(
    'household',
  );
  @override
  late final GeneratedColumn<String> household = GeneratedColumn<String>(
    'household',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeMeta = const VerificationMeta('recipe');
  @override
  late final GeneratedColumn<String> recipe = GeneratedColumn<String>(
    'recipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    household,
    recipe,
    version,
    bytes,
    openedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'large_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LargePhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('household')) {
      context.handle(
        _householdMeta,
        household.isAcceptableOrUnknown(data['household']!, _householdMeta),
      );
    } else if (isInserting) {
      context.missing(_householdMeta);
    }
    if (data.containsKey('recipe')) {
      context.handle(
        _recipeMeta,
        recipe.isAcceptableOrUnknown(data['recipe']!, _recipeMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {household, recipe};
  @override
  LargePhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LargePhotoRow(
      household: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}household'],
      )!,
      recipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
    );
  }

  @override
  $LargePhotosTable createAlias(String alias) {
    return $LargePhotosTable(attachedDatabase, alias);
  }
}

class LargePhotoRow extends DataClass implements Insertable<LargePhotoRow> {
  final String household;
  final String recipe;
  final String version;
  final Uint8List bytes;
  final DateTime openedAt;
  const LargePhotoRow({
    required this.household,
    required this.recipe,
    required this.version,
    required this.bytes,
    required this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['household'] = Variable<String>(household);
    map['recipe'] = Variable<String>(recipe);
    map['version'] = Variable<String>(version);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['opened_at'] = Variable<DateTime>(openedAt);
    return map;
  }

  LargePhotosCompanion toCompanion(bool nullToAbsent) {
    return LargePhotosCompanion(
      household: Value(household),
      recipe: Value(recipe),
      version: Value(version),
      bytes: Value(bytes),
      openedAt: Value(openedAt),
    );
  }

  factory LargePhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LargePhotoRow(
      household: serializer.fromJson<String>(json['household']),
      recipe: serializer.fromJson<String>(json['recipe']),
      version: serializer.fromJson<String>(json['version']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'household': serializer.toJson<String>(household),
      'recipe': serializer.toJson<String>(recipe),
      'version': serializer.toJson<String>(version),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'openedAt': serializer.toJson<DateTime>(openedAt),
    };
  }

  LargePhotoRow copyWith({
    String? household,
    String? recipe,
    String? version,
    Uint8List? bytes,
    DateTime? openedAt,
  }) => LargePhotoRow(
    household: household ?? this.household,
    recipe: recipe ?? this.recipe,
    version: version ?? this.version,
    bytes: bytes ?? this.bytes,
    openedAt: openedAt ?? this.openedAt,
  );
  LargePhotoRow copyWithCompanion(LargePhotosCompanion data) {
    return LargePhotoRow(
      household: data.household.present ? data.household.value : this.household,
      recipe: data.recipe.present ? data.recipe.value : this.recipe,
      version: data.version.present ? data.version.value : this.version,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LargePhotoRow(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('version: $version, ')
          ..write('bytes: $bytes, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    household,
    recipe,
    version,
    $driftBlobEquality.hash(bytes),
    openedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LargePhotoRow &&
          other.household == this.household &&
          other.recipe == this.recipe &&
          other.version == this.version &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.openedAt == this.openedAt);
}

class LargePhotosCompanion extends UpdateCompanion<LargePhotoRow> {
  final Value<String> household;
  final Value<String> recipe;
  final Value<String> version;
  final Value<Uint8List> bytes;
  final Value<DateTime> openedAt;
  final Value<int> rowid;
  const LargePhotosCompanion({
    this.household = const Value.absent(),
    this.recipe = const Value.absent(),
    this.version = const Value.absent(),
    this.bytes = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LargePhotosCompanion.insert({
    required String household,
    required String recipe,
    required String version,
    required Uint8List bytes,
    required DateTime openedAt,
    this.rowid = const Value.absent(),
  }) : household = Value(household),
       recipe = Value(recipe),
       version = Value(version),
       bytes = Value(bytes),
       openedAt = Value(openedAt);
  static Insertable<LargePhotoRow> custom({
    Expression<String>? household,
    Expression<String>? recipe,
    Expression<String>? version,
    Expression<Uint8List>? bytes,
    Expression<DateTime>? openedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (household != null) 'household': household,
      if (recipe != null) 'recipe': recipe,
      if (version != null) 'version': version,
      if (bytes != null) 'bytes': bytes,
      if (openedAt != null) 'opened_at': openedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LargePhotosCompanion copyWith({
    Value<String>? household,
    Value<String>? recipe,
    Value<String>? version,
    Value<Uint8List>? bytes,
    Value<DateTime>? openedAt,
    Value<int>? rowid,
  }) {
    return LargePhotosCompanion(
      household: household ?? this.household,
      recipe: recipe ?? this.recipe,
      version: version ?? this.version,
      bytes: bytes ?? this.bytes,
      openedAt: openedAt ?? this.openedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (household.present) {
      map['household'] = Variable<String>(household.value);
    }
    if (recipe.present) {
      map['recipe'] = Variable<String>(recipe.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LargePhotosCompanion(')
          ..write('household: $household, ')
          ..write('recipe: $recipe, ')
          ..write('version: $version, ')
          ..write('bytes: $bytes, ')
          ..write('openedAt: $openedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KitchenDatabase extends GeneratedDatabase {
  _$KitchenDatabase(QueryExecutor e) : super(e);
  $KitchenDatabaseManager get managers => $KitchenDatabaseManager(this);
  late final $RecipeCopiesTable recipeCopies = $RecipeCopiesTable(this);
  late final $RecipeLinesTable recipeLines = $RecipeLinesTable(this);
  late final $RecipePhotosTable recipePhotos = $RecipePhotosTable(this);
  late final $CookbookCopiesTable cookbookCopies = $CookbookCopiesTable(this);
  late final $RecipeSyncsTable recipeSyncs = $RecipeSyncsTable(this);
  late final $ListChoicesTable listChoices = $ListChoicesTable(this);
  late final $RecipeChoicesTable recipeChoices = $RecipeChoicesTable(this);
  late final $LargePhotosTable largePhotos = $LargePhotosTable(this);
  late final RecipeDao recipeDao = RecipeDao(this as KitchenDatabase);
  late final RecipePageDao recipePageDao = RecipePageDao(
    this as KitchenDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    recipeCopies,
    recipeLines,
    recipePhotos,
    cookbookCopies,
    recipeSyncs,
    listChoices,
    recipeChoices,
    largePhotos,
  ];
}

typedef $$RecipeCopiesTableCreateCompanionBuilder =
    RecipeCopiesCompanion Function({
      required String household,
      required String id,
      required String stamp,
      required String listing,
      required String recipe,
      Value<int> rowid,
    });
typedef $$RecipeCopiesTableUpdateCompanionBuilder =
    RecipeCopiesCompanion Function({
      Value<String> household,
      Value<String> id,
      Value<String> stamp,
      Value<String> listing,
      Value<String> recipe,
      Value<int> rowid,
    });

class $$RecipeCopiesTableFilterComposer
    extends Composer<_$KitchenDatabase, $RecipeCopiesTable> {
  $$RecipeCopiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listing => $composableBuilder(
    column: $table.listing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeCopiesTableOrderingComposer
    extends Composer<_$KitchenDatabase, $RecipeCopiesTable> {
  $$RecipeCopiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listing => $composableBuilder(
    column: $table.listing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeCopiesTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $RecipeCopiesTable> {
  $$RecipeCopiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stamp =>
      $composableBuilder(column: $table.stamp, builder: (column) => column);

  GeneratedColumn<String> get listing =>
      $composableBuilder(column: $table.listing, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);
}

class $$RecipeCopiesTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $RecipeCopiesTable,
          RecipeCopyRow,
          $$RecipeCopiesTableFilterComposer,
          $$RecipeCopiesTableOrderingComposer,
          $$RecipeCopiesTableAnnotationComposer,
          $$RecipeCopiesTableCreateCompanionBuilder,
          $$RecipeCopiesTableUpdateCompanionBuilder,
          (
            RecipeCopyRow,
            BaseReferences<
              _$KitchenDatabase,
              $RecipeCopiesTable,
              RecipeCopyRow
            >,
          ),
          RecipeCopyRow,
          PrefetchHooks Function()
        > {
  $$RecipeCopiesTableTableManager(
    _$KitchenDatabase db,
    $RecipeCopiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeCopiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeCopiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeCopiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> stamp = const Value.absent(),
                Value<String> listing = const Value.absent(),
                Value<String> recipe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeCopiesCompanion(
                household: household,
                id: id,
                stamp: stamp,
                listing: listing,
                recipe: recipe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String id,
                required String stamp,
                required String listing,
                required String recipe,
                Value<int> rowid = const Value.absent(),
              }) => RecipeCopiesCompanion.insert(
                household: household,
                id: id,
                stamp: stamp,
                listing: listing,
                recipe: recipe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeCopiesTable, RecipeCopyRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $RecipeCopiesTable,
                    RecipeCopyRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeCopiesTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $RecipeCopiesTable,
      RecipeCopyRow,
      $$RecipeCopiesTableFilterComposer,
      $$RecipeCopiesTableOrderingComposer,
      $$RecipeCopiesTableAnnotationComposer,
      $$RecipeCopiesTableCreateCompanionBuilder,
      $$RecipeCopiesTableUpdateCompanionBuilder,
      (
        RecipeCopyRow,
        BaseReferences<_$KitchenDatabase, $RecipeCopiesTable, RecipeCopyRow>,
      ),
      RecipeCopyRow,
      PrefetchHooks Function()
    >;
typedef $$RecipeLinesTableCreateCompanionBuilder =
    RecipeLinesCompanion Function({
      required String household,
      required String recipe,
      required int position,
      required String kind,
      required String content,
      required String folded,
      Value<int> rowid,
    });
typedef $$RecipeLinesTableUpdateCompanionBuilder =
    RecipeLinesCompanion Function({
      Value<String> household,
      Value<String> recipe,
      Value<int> position,
      Value<String> kind,
      Value<String> content,
      Value<String> folded,
      Value<int> rowid,
    });

class $$RecipeLinesTableFilterComposer
    extends Composer<_$KitchenDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeLinesTableOrderingComposer
    extends Composer<_$KitchenDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeLinesTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get folded =>
      $composableBuilder(column: $table.folded, builder: (column) => column);
}

class $$RecipeLinesTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $RecipeLinesTable,
          RecipeLineRow,
          $$RecipeLinesTableFilterComposer,
          $$RecipeLinesTableOrderingComposer,
          $$RecipeLinesTableAnnotationComposer,
          $$RecipeLinesTableCreateCompanionBuilder,
          $$RecipeLinesTableUpdateCompanionBuilder,
          (
            RecipeLineRow,
            BaseReferences<_$KitchenDatabase, $RecipeLinesTable, RecipeLineRow>,
          ),
          RecipeLineRow,
          PrefetchHooks Function()
        > {
  $$RecipeLinesTableTableManager(_$KitchenDatabase db, $RecipeLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> recipe = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> folded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesCompanion(
                household: household,
                recipe: recipe,
                position: position,
                kind: kind,
                content: content,
                folded: folded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String recipe,
                required int position,
                required String kind,
                required String content,
                required String folded,
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesCompanion.insert(
                household: household,
                recipe: recipe,
                position: position,
                kind: kind,
                content: content,
                folded: folded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeLinesTable, RecipeLineRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $RecipeLinesTable,
                    RecipeLineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $RecipeLinesTable,
      RecipeLineRow,
      $$RecipeLinesTableFilterComposer,
      $$RecipeLinesTableOrderingComposer,
      $$RecipeLinesTableAnnotationComposer,
      $$RecipeLinesTableCreateCompanionBuilder,
      $$RecipeLinesTableUpdateCompanionBuilder,
      (
        RecipeLineRow,
        BaseReferences<_$KitchenDatabase, $RecipeLinesTable, RecipeLineRow>,
      ),
      RecipeLineRow,
      PrefetchHooks Function()
    >;
typedef $$RecipePhotosTableCreateCompanionBuilder =
    RecipePhotosCompanion Function({
      required String household,
      required String recipe,
      required String version,
      required Uint8List bytes,
      Value<int> rowid,
    });
typedef $$RecipePhotosTableUpdateCompanionBuilder =
    RecipePhotosCompanion Function({
      Value<String> household,
      Value<String> recipe,
      Value<String> version,
      Value<Uint8List> bytes,
      Value<int> rowid,
    });

class $$RecipePhotosTableFilterComposer
    extends Composer<_$KitchenDatabase, $RecipePhotosTable> {
  $$RecipePhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipePhotosTableOrderingComposer
    extends Composer<_$KitchenDatabase, $RecipePhotosTable> {
  $$RecipePhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipePhotosTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $RecipePhotosTable> {
  $$RecipePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$RecipePhotosTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $RecipePhotosTable,
          RecipePhotoRow,
          $$RecipePhotosTableFilterComposer,
          $$RecipePhotosTableOrderingComposer,
          $$RecipePhotosTableAnnotationComposer,
          $$RecipePhotosTableCreateCompanionBuilder,
          $$RecipePhotosTableUpdateCompanionBuilder,
          (
            RecipePhotoRow,
            BaseReferences<
              _$KitchenDatabase,
              $RecipePhotosTable,
              RecipePhotoRow
            >,
          ),
          RecipePhotoRow,
          PrefetchHooks Function()
        > {
  $$RecipePhotosTableTableManager(
    _$KitchenDatabase db,
    $RecipePhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> recipe = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipePhotosCompanion(
                household: household,
                recipe: recipe,
                version: version,
                bytes: bytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String recipe,
                required String version,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => RecipePhotosCompanion.insert(
                household: household,
                recipe: recipe,
                version: version,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipePhotosTable, RecipePhotoRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $RecipePhotosTable,
                    RecipePhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $RecipePhotosTable,
      RecipePhotoRow,
      $$RecipePhotosTableFilterComposer,
      $$RecipePhotosTableOrderingComposer,
      $$RecipePhotosTableAnnotationComposer,
      $$RecipePhotosTableCreateCompanionBuilder,
      $$RecipePhotosTableUpdateCompanionBuilder,
      (
        RecipePhotoRow,
        BaseReferences<_$KitchenDatabase, $RecipePhotosTable, RecipePhotoRow>,
      ),
      RecipePhotoRow,
      PrefetchHooks Function()
    >;
typedef $$CookbookCopiesTableCreateCompanionBuilder =
    CookbookCopiesCompanion Function({
      required String household,
      required String id,
      required int position,
      required String listing,
      Value<int> rowid,
    });
typedef $$CookbookCopiesTableUpdateCompanionBuilder =
    CookbookCopiesCompanion Function({
      Value<String> household,
      Value<String> id,
      Value<int> position,
      Value<String> listing,
      Value<int> rowid,
    });

class $$CookbookCopiesTableFilterComposer
    extends Composer<_$KitchenDatabase, $CookbookCopiesTable> {
  $$CookbookCopiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listing => $composableBuilder(
    column: $table.listing,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CookbookCopiesTableOrderingComposer
    extends Composer<_$KitchenDatabase, $CookbookCopiesTable> {
  $$CookbookCopiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listing => $composableBuilder(
    column: $table.listing,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CookbookCopiesTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $CookbookCopiesTable> {
  $$CookbookCopiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get listing =>
      $composableBuilder(column: $table.listing, builder: (column) => column);
}

class $$CookbookCopiesTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $CookbookCopiesTable,
          CookbookCopyRow,
          $$CookbookCopiesTableFilterComposer,
          $$CookbookCopiesTableOrderingComposer,
          $$CookbookCopiesTableAnnotationComposer,
          $$CookbookCopiesTableCreateCompanionBuilder,
          $$CookbookCopiesTableUpdateCompanionBuilder,
          (
            CookbookCopyRow,
            BaseReferences<
              _$KitchenDatabase,
              $CookbookCopiesTable,
              CookbookCopyRow
            >,
          ),
          CookbookCopyRow,
          PrefetchHooks Function()
        > {
  $$CookbookCopiesTableTableManager(
    _$KitchenDatabase db,
    $CookbookCopiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CookbookCopiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CookbookCopiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CookbookCopiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> listing = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CookbookCopiesCompanion(
                household: household,
                id: id,
                position: position,
                listing: listing,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String id,
                required int position,
                required String listing,
                Value<int> rowid = const Value.absent(),
              }) => CookbookCopiesCompanion.insert(
                household: household,
                id: id,
                position: position,
                listing: listing,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CookbookCopiesTable, CookbookCopyRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $CookbookCopiesTable,
                    CookbookCopyRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CookbookCopiesTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $CookbookCopiesTable,
      CookbookCopyRow,
      $$CookbookCopiesTableFilterComposer,
      $$CookbookCopiesTableOrderingComposer,
      $$CookbookCopiesTableAnnotationComposer,
      $$CookbookCopiesTableCreateCompanionBuilder,
      $$CookbookCopiesTableUpdateCompanionBuilder,
      (
        CookbookCopyRow,
        BaseReferences<
          _$KitchenDatabase,
          $CookbookCopiesTable,
          CookbookCopyRow
        >,
      ),
      CookbookCopyRow,
      PrefetchHooks Function()
    >;
typedef $$RecipeSyncsTableCreateCompanionBuilder =
    RecipeSyncsCompanion Function({
      required String household,
      required int total,
      Value<int> leftOut,
      Value<DateTime?> syncedAt,
      required int appLevel,
      Value<int> rowid,
    });
typedef $$RecipeSyncsTableUpdateCompanionBuilder =
    RecipeSyncsCompanion Function({
      Value<String> household,
      Value<int> total,
      Value<int> leftOut,
      Value<DateTime?> syncedAt,
      Value<int> appLevel,
      Value<int> rowid,
    });

class $$RecipeSyncsTableFilterComposer
    extends Composer<_$KitchenDatabase, $RecipeSyncsTable> {
  $$RecipeSyncsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appLevel => $composableBuilder(
    column: $table.appLevel,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeSyncsTableOrderingComposer
    extends Composer<_$KitchenDatabase, $RecipeSyncsTable> {
  $$RecipeSyncsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appLevel => $composableBuilder(
    column: $table.appLevel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeSyncsTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $RecipeSyncsTable> {
  $$RecipeSyncsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get leftOut =>
      $composableBuilder(column: $table.leftOut, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get appLevel =>
      $composableBuilder(column: $table.appLevel, builder: (column) => column);
}

class $$RecipeSyncsTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $RecipeSyncsTable,
          RecipeSyncRow,
          $$RecipeSyncsTableFilterComposer,
          $$RecipeSyncsTableOrderingComposer,
          $$RecipeSyncsTableAnnotationComposer,
          $$RecipeSyncsTableCreateCompanionBuilder,
          $$RecipeSyncsTableUpdateCompanionBuilder,
          (
            RecipeSyncRow,
            BaseReferences<_$KitchenDatabase, $RecipeSyncsTable, RecipeSyncRow>,
          ),
          RecipeSyncRow,
          PrefetchHooks Function()
        > {
  $$RecipeSyncsTableTableManager(_$KitchenDatabase db, $RecipeSyncsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeSyncsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeSyncsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeSyncsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> leftOut = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> appLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeSyncsCompanion(
                household: household,
                total: total,
                leftOut: leftOut,
                syncedAt: syncedAt,
                appLevel: appLevel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required int total,
                Value<int> leftOut = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                required int appLevel,
                Value<int> rowid = const Value.absent(),
              }) => RecipeSyncsCompanion.insert(
                household: household,
                total: total,
                leftOut: leftOut,
                syncedAt: syncedAt,
                appLevel: appLevel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeSyncsTable, RecipeSyncRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $RecipeSyncsTable,
                    RecipeSyncRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeSyncsTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $RecipeSyncsTable,
      RecipeSyncRow,
      $$RecipeSyncsTableFilterComposer,
      $$RecipeSyncsTableOrderingComposer,
      $$RecipeSyncsTableAnnotationComposer,
      $$RecipeSyncsTableCreateCompanionBuilder,
      $$RecipeSyncsTableUpdateCompanionBuilder,
      (
        RecipeSyncRow,
        BaseReferences<_$KitchenDatabase, $RecipeSyncsTable, RecipeSyncRow>,
      ),
      RecipeSyncRow,
      PrefetchHooks Function()
    >;
typedef $$ListChoicesTableCreateCompanionBuilder =
    ListChoicesCompanion Function({
      required String household,
      Value<String?> recipeOrder,
      Value<String?> amountView,
      Value<int> rowid,
    });
typedef $$ListChoicesTableUpdateCompanionBuilder =
    ListChoicesCompanion Function({
      Value<String> household,
      Value<String?> recipeOrder,
      Value<String?> amountView,
      Value<int> rowid,
    });

class $$ListChoicesTableFilterComposer
    extends Composer<_$KitchenDatabase, $ListChoicesTable> {
  $$ListChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeOrder => $composableBuilder(
    column: $table.recipeOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountView => $composableBuilder(
    column: $table.amountView,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListChoicesTableOrderingComposer
    extends Composer<_$KitchenDatabase, $ListChoicesTable> {
  $$ListChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeOrder => $composableBuilder(
    column: $table.recipeOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountView => $composableBuilder(
    column: $table.amountView,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListChoicesTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $ListChoicesTable> {
  $$ListChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get recipeOrder => $composableBuilder(
    column: $table.recipeOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amountView => $composableBuilder(
    column: $table.amountView,
    builder: (column) => column,
  );
}

class $$ListChoicesTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $ListChoicesTable,
          ListChoiceRow,
          $$ListChoicesTableFilterComposer,
          $$ListChoicesTableOrderingComposer,
          $$ListChoicesTableAnnotationComposer,
          $$ListChoicesTableCreateCompanionBuilder,
          $$ListChoicesTableUpdateCompanionBuilder,
          (
            ListChoiceRow,
            BaseReferences<_$KitchenDatabase, $ListChoicesTable, ListChoiceRow>,
          ),
          ListChoiceRow,
          PrefetchHooks Function()
        > {
  $$ListChoicesTableTableManager(_$KitchenDatabase db, $ListChoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String?> recipeOrder = const Value.absent(),
                Value<String?> amountView = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListChoicesCompanion(
                household: household,
                recipeOrder: recipeOrder,
                amountView: amountView,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                Value<String?> recipeOrder = const Value.absent(),
                Value<String?> amountView = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListChoicesCompanion.insert(
                household: household,
                recipeOrder: recipeOrder,
                amountView: amountView,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListChoicesTable, ListChoiceRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $ListChoicesTable,
                    ListChoiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $ListChoicesTable,
      ListChoiceRow,
      $$ListChoicesTableFilterComposer,
      $$ListChoicesTableOrderingComposer,
      $$ListChoicesTableAnnotationComposer,
      $$ListChoicesTableCreateCompanionBuilder,
      $$ListChoicesTableUpdateCompanionBuilder,
      (
        ListChoiceRow,
        BaseReferences<_$KitchenDatabase, $ListChoicesTable, ListChoiceRow>,
      ),
      ListChoiceRow,
      PrefetchHooks Function()
    >;
typedef $$RecipeChoicesTableCreateCompanionBuilder =
    RecipeChoicesCompanion Function({
      required String household,
      required String recipe,
      required String scale,
      required String view,
      Value<int> rowid,
    });
typedef $$RecipeChoicesTableUpdateCompanionBuilder =
    RecipeChoicesCompanion Function({
      Value<String> household,
      Value<String> recipe,
      Value<String> scale,
      Value<String> view,
      Value<int> rowid,
    });

class $$RecipeChoicesTableFilterComposer
    extends Composer<_$KitchenDatabase, $RecipeChoicesTable> {
  $$RecipeChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipeChoicesTableOrderingComposer
    extends Composer<_$KitchenDatabase, $RecipeChoicesTable> {
  $$RecipeChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipeChoicesTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $RecipeChoicesTable> {
  $$RecipeChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);

  GeneratedColumn<String> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<String> get view =>
      $composableBuilder(column: $table.view, builder: (column) => column);
}

class $$RecipeChoicesTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $RecipeChoicesTable,
          RecipeChoiceRow,
          $$RecipeChoicesTableFilterComposer,
          $$RecipeChoicesTableOrderingComposer,
          $$RecipeChoicesTableAnnotationComposer,
          $$RecipeChoicesTableCreateCompanionBuilder,
          $$RecipeChoicesTableUpdateCompanionBuilder,
          (
            RecipeChoiceRow,
            BaseReferences<
              _$KitchenDatabase,
              $RecipeChoicesTable,
              RecipeChoiceRow
            >,
          ),
          RecipeChoiceRow,
          PrefetchHooks Function()
        > {
  $$RecipeChoicesTableTableManager(
    _$KitchenDatabase db,
    $RecipeChoicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> recipe = const Value.absent(),
                Value<String> scale = const Value.absent(),
                Value<String> view = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeChoicesCompanion(
                household: household,
                recipe: recipe,
                scale: scale,
                view: view,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String recipe,
                required String scale,
                required String view,
                Value<int> rowid = const Value.absent(),
              }) => RecipeChoicesCompanion.insert(
                household: household,
                recipe: recipe,
                scale: scale,
                view: view,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeChoicesTable, RecipeChoiceRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $RecipeChoicesTable,
                    RecipeChoiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipeChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $RecipeChoicesTable,
      RecipeChoiceRow,
      $$RecipeChoicesTableFilterComposer,
      $$RecipeChoicesTableOrderingComposer,
      $$RecipeChoicesTableAnnotationComposer,
      $$RecipeChoicesTableCreateCompanionBuilder,
      $$RecipeChoicesTableUpdateCompanionBuilder,
      (
        RecipeChoiceRow,
        BaseReferences<_$KitchenDatabase, $RecipeChoicesTable, RecipeChoiceRow>,
      ),
      RecipeChoiceRow,
      PrefetchHooks Function()
    >;
typedef $$LargePhotosTableCreateCompanionBuilder =
    LargePhotosCompanion Function({
      required String household,
      required String recipe,
      required String version,
      required Uint8List bytes,
      required DateTime openedAt,
      Value<int> rowid,
    });
typedef $$LargePhotosTableUpdateCompanionBuilder =
    LargePhotosCompanion Function({
      Value<String> household,
      Value<String> recipe,
      Value<String> version,
      Value<Uint8List> bytes,
      Value<DateTime> openedAt,
      Value<int> rowid,
    });

class $$LargePhotosTableFilterComposer
    extends Composer<_$KitchenDatabase, $LargePhotosTable> {
  $$LargePhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LargePhotosTableOrderingComposer
    extends Composer<_$KitchenDatabase, $LargePhotosTable> {
  $$LargePhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get household => $composableBuilder(
    column: $table.household,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipe => $composableBuilder(
    column: $table.recipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LargePhotosTableAnnotationComposer
    extends Composer<_$KitchenDatabase, $LargePhotosTable> {
  $$LargePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get household =>
      $composableBuilder(column: $table.household, builder: (column) => column);

  GeneratedColumn<String> get recipe =>
      $composableBuilder(column: $table.recipe, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$LargePhotosTableTableManager
    extends
        RootTableManager<
          _$KitchenDatabase,
          $LargePhotosTable,
          LargePhotoRow,
          $$LargePhotosTableFilterComposer,
          $$LargePhotosTableOrderingComposer,
          $$LargePhotosTableAnnotationComposer,
          $$LargePhotosTableCreateCompanionBuilder,
          $$LargePhotosTableUpdateCompanionBuilder,
          (
            LargePhotoRow,
            BaseReferences<_$KitchenDatabase, $LargePhotosTable, LargePhotoRow>,
          ),
          LargePhotoRow,
          PrefetchHooks Function()
        > {
  $$LargePhotosTableTableManager(_$KitchenDatabase db, $LargePhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LargePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LargePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LargePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> household = const Value.absent(),
                Value<String> recipe = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LargePhotosCompanion(
                household: household,
                recipe: recipe,
                version: version,
                bytes: bytes,
                openedAt: openedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String household,
                required String recipe,
                required String version,
                required Uint8List bytes,
                required DateTime openedAt,
                Value<int> rowid = const Value.absent(),
              }) => LargePhotosCompanion.insert(
                household: household,
                recipe: recipe,
                version: version,
                bytes: bytes,
                openedAt: openedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LargePhotosTable, LargePhotoRow>(table),
                  BaseReferences<
                    _$KitchenDatabase,
                    $LargePhotosTable,
                    LargePhotoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LargePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$KitchenDatabase,
      $LargePhotosTable,
      LargePhotoRow,
      $$LargePhotosTableFilterComposer,
      $$LargePhotosTableOrderingComposer,
      $$LargePhotosTableAnnotationComposer,
      $$LargePhotosTableCreateCompanionBuilder,
      $$LargePhotosTableUpdateCompanionBuilder,
      (
        LargePhotoRow,
        BaseReferences<_$KitchenDatabase, $LargePhotosTable, LargePhotoRow>,
      ),
      LargePhotoRow,
      PrefetchHooks Function()
    >;

class $KitchenDatabaseManager {
  final _$KitchenDatabase _db;
  $KitchenDatabaseManager(this._db);
  $$RecipeCopiesTableTableManager get recipeCopies =>
      $$RecipeCopiesTableTableManager(_db, _db.recipeCopies);
  $$RecipeLinesTableTableManager get recipeLines =>
      $$RecipeLinesTableTableManager(_db, _db.recipeLines);
  $$RecipePhotosTableTableManager get recipePhotos =>
      $$RecipePhotosTableTableManager(_db, _db.recipePhotos);
  $$CookbookCopiesTableTableManager get cookbookCopies =>
      $$CookbookCopiesTableTableManager(_db, _db.cookbookCopies);
  $$RecipeSyncsTableTableManager get recipeSyncs =>
      $$RecipeSyncsTableTableManager(_db, _db.recipeSyncs);
  $$ListChoicesTableTableManager get listChoices =>
      $$ListChoicesTableTableManager(_db, _db.listChoices);
  $$RecipeChoicesTableTableManager get recipeChoices =>
      $$RecipeChoicesTableTableManager(_db, _db.recipeChoices);
  $$LargePhotosTableTableManager get largePhotos =>
      $$LargePhotosTableTableManager(_db, _db.largePhotos);
}
