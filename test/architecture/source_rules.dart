import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// What the files of one folder of `lib` may import.
class FolderRule {
  const FolderRule({
    this.folders = const {},
    this.packages = const {},
    this.dartLibraries = const {},
  });

  /// Folders of `lib`, beside the file's own.
  final Set<String> folders;

  /// Whole package addresses, so that a package's other libraries are refused.
  final Set<String> packages;

  final Set<String> dartLibraries;
}

const _flutterForPlugins = {
  'package:flutter/foundation.dart',
  'package:flutter/services.dart',
};
const _flutterForLook = {
  'package:flutter/foundation.dart',
  'package:flutter/gestures.dart',
  'package:flutter/rendering.dart',
  'package:flutter/services.dart',
  'package:flutter/widgets.dart',
  'package:material_ui/material_ui.dart',
};
const _riverpod = {
  'package:flutter_riverpod/flutter_riverpod.dart',
  'package:riverpod_annotation/riverpod_annotation.dart',
};

const folderRules = {
  'kitchen': FolderRule(dartLibraries: {'dart:collection'}),
  'domain': FolderRule(
    folders: {'kitchen'},
    dartLibraries: {'dart:collection', 'dart:convert', 'dart:math'},
  ),
  'platform': FolderRule(
    packages: {
      ..._flutterForPlugins,
      'package:riverpod_annotation/riverpod_annotation.dart',
    },
    dartLibraries: {'dart:async', 'dart:io', 'dart:typed_data'},
  ),
  'data': FolderRule(
    folders: {'domain', 'kitchen', 'platform'},
    packages: {'package:riverpod_annotation/riverpod_annotation.dart'},
    dartLibraries: {
      'dart:async',
      'dart:collection',
      'dart:convert',
      'dart:io',
      'dart:typed_data',
    },
  ),
  'ui': FolderRule(
    packages: _flutterForLook,
    dartLibraries: {'dart:async', 'dart:math', 'dart:ui'},
  ),
  'features': FolderRule(
    folders: {'data', 'domain', 'kitchen', 'platform', 'ui'},
    packages: {'package:flutter/widgets.dart', ..._riverpod},
    dartLibraries: {'dart:async', 'dart:collection', 'dart:math'},
  ),
  'app': FolderRule(
    folders: {'data', 'domain', 'features', 'platform', 'ui'},
    packages: {..._flutterForLook, ..._riverpod},
    dartLibraries: {'dart:async', 'dart:ui'},
  ),
};

const _mainRule = FolderRule(
  folders: {'app'},
  packages: {'package:flutter/widgets.dart'},
);

/// Folders that only the rest of `lib/data` may import.
const _insideData = ['data/api/', 'data/database/'];

const _handWrittenProviders = {
  'Provider',
  'FutureProvider',
  'StreamProvider',
  'NotifierProvider',
  'AsyncNotifierProvider',
  'StreamNotifierProvider',
};

/// Finds what breaks the rules of `doc/architecture.md` in [sources], which
/// holds each file's content under its path from `lib`.
List<String> findBrokenRules(Map<String, String> sources) => [
  for (final MapEntry(key: path, value: content) in sources.entries)
    ..._findBrokenRulesInFile(path, content),
];

List<String> _findBrokenRulesInFile(String path, String content) {
  final folder = path.contains('/') ? path.split('/').first : null;
  final rule = path == 'main.dart' ? _mainRule : folderRules[folder];
  if (rule == null) {
    return [
      '$path: only main.dart and the folders ${folderRules.keys.join(', ')} '
          'are in lib.',
    ];
  }
  if (folder == 'features' && path.split('/').length < 3) {
    return ['$path: a file in features is in the folder of one feature.'];
  }

  final unit = parseString(
    content: content,
    path: path,
    featureSet: FeatureSet.latestLanguageVersion(),
  ).unit;
  return [
    for (final address in _readImportedAddresses(unit))
      if (_explainRefusal(path, folder, rule, address) case final reason?)
        '$path imports $address: $reason',
    ..._findForbiddenCode(path, folder, unit),
  ];
}

Iterable<String> _readImportedAddresses(CompilationUnit unit) sync* {
  for (final directive in unit.directives.whereType<NamespaceDirective>()) {
    yield directive.uri.stringValue ?? '';
    for (final configuration in directive.configurations) {
      yield configuration.uri.stringValue ?? '';
    }
  }
}

String? _explainRefusal(
  String path,
  String? folder,
  FolderRule rule,
  String address,
) {
  if (address.startsWith('dart:')) {
    return rule.dartLibraries.contains(address)
        ? null
        : '${folder ?? path} may import ${_list(rule.dartLibraries)} of Dart.';
  }
  const ours = 'package:kung_food/';
  if (address.startsWith('package:') && !address.startsWith(ours)) {
    return rule.packages.contains(address)
        ? null
        : '${folder ?? path} may import ${_list(rule.packages)}.';
  }

  final target = address.startsWith(ours)
      ? address.substring(ours.length)
      : Uri.parse(path).resolve(address).path;
  final targetFolder = target.split('/').first;
  if (targetFolder != folder && !rule.folders.contains(targetFolder)) {
    return '${folder ?? path} may import ${_list(rule.folders)}.';
  }
  if (folder != 'data' && _insideData.any(target.startsWith)) {
    return 'only lib/data uses the API client and the database.';
  }
  if (folder == 'features' && targetFolder == 'features') {
    final feature = path.split('/')[1];
    final targetFeature = target.split('/')[1];
    if (targetFeature != feature && targetFeature != 'shared') {
      return 'a feature may import only itself and features/shared.';
    }
  }
  return null;
}

String _list(Set<String> names) => names.isEmpty ? 'none' : names.join(', ');

Iterable<String> _findForbiddenCode(
  String path,
  String? folder,
  CompilationUnit unit,
) sync* {
  for (
    Token token = unit.beginToken;
    token.type != TokenType.EOF;
    token = token.next!
  ) {
    final line = unit.lineInfo.getLocation(token.offset).lineNumber;
    if (folder == 'kitchen' && _isFloatingPoint(token)) {
      yield '$path:$line: ${token.lexeme} is or gives a floating point number. '
          'The Kitchen is exact.';
    }
    if (folder != 'app' && token.lexeme == 'ProviderScope') {
      yield '$path:$line: ProviderScope is only in lib/app.';
    }
    if (_handWrittenProviders.contains(token.lexeme)) {
      yield '$path:$line: a provider is made with @riverpod.';
    }
    if (folder != 'platform' && _readsTheTime(token)) {
      yield '$path:$line: the time is read only in lib/platform.';
    }
  }
}

bool _isFloatingPoint(Token token) =>
    token.type == TokenType.DOUBLE ||
    const {'double', 'num', 'toDouble', '/', '/='}.contains(token.lexeme);

/// Finds `DateTime.now` and `DateTime.timestamp()`, also written as `.now()`.
bool _readsTheTime(Token token) =>
    token.lexeme == '.' &&
    (token.next!.lexeme == 'now' ||
        token.next!.lexeme == 'timestamp' && token.next!.next!.lexeme == '(');
