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

/// Packages that only the shared widgets use.
const _packagesOfLook = {
  'package:lucide_icons_flutter/lucide_icons.dart',
  'package:path_parsing/path_parsing.dart',
  'package:unorm_dart/unorm_dart.dart',
};
const _riverpod = {
  'package:flutter_riverpod/flutter_riverpod.dart',
  'package:flutter_riverpod/misc.dart',
  'package:riverpod_annotation/riverpod_annotation.dart',
};

const folderRules = {
  'kitchen': FolderRule(dartLibraries: {'dart:collection'}),
  'domain': FolderRule(
    folders: {'kitchen'},
    packages: {'package:unorm_dart/unorm_dart.dart'},
    dartLibraries: {'dart:collection', 'dart:convert', 'dart:math'},
  ),
  'platform': FolderRule(
    packages: {
      ..._flutterForPlugins,
      'package:cronet_http/cronet_http.dart',
      'package:cupertino_http/cupertino_http.dart',
      'package:device_info_plus/device_info_plus.dart',
      'package:flutter_secure_storage/flutter_secure_storage.dart',
      'package:http/http.dart',
      'package:objective_c/objective_c.dart',
      'package:path_provider/path_provider.dart',
      'package:riverpod_annotation/riverpod_annotation.dart',
      'package:url_launcher/url_launcher.dart',
    },
    dartLibraries: {'dart:async', 'dart:io', 'dart:typed_data'},
  ),
  'data': FolderRule(
    folders: {'domain', 'kitchen', 'platform'},
    packages: {
      'package:crypto/crypto.dart',
      'package:http/http.dart',
      'package:riverpod_annotation/riverpod_annotation.dart',
    },
    dartLibraries: {
      'dart:async',
      'dart:collection',
      'dart:convert',
      'dart:io',
      'dart:math',
      'dart:typed_data',
    },
  ),
  'ui': FolderRule(
    packages: {..._flutterForLook, ..._packagesOfLook},
    dartLibraries: {'dart:async', 'dart:math', 'dart:ui'},
  ),
  'features': FolderRule(
    folders: {'data', 'domain', 'kitchen', 'platform', 'ui'},
    packages: {'package:flutter/widgets.dart', ..._riverpod},
    dartLibraries: {
      'dart:async',
      'dart:collection',
      'dart:math',
      'dart:typed_data',
    },
  ),
  'app': FolderRule(
    folders: {'data', 'domain', 'features', 'platform', 'ui'},
    packages: {..._flutterForLook, ..._riverpod},
    dartLibraries: {'dart:async', 'dart:ui'},
  ),
};

/// Packages that only `lib/data/database` may import, beside those of data.
const _packagesOfDatabase = {
  'package:drift/drift.dart',
  'package:drift/native.dart',
  'package:drift/remote.dart',
  'package:sqlite3/common.dart',
};

const _mainRule = FolderRule(
  folders: {'app'},
  packages: {'package:flutter/widgets.dart'},
);

/// Folders that only the rest of `lib/data` may import.
const _insideData = ['data/api/', 'data/database/'];

const _riverpodRoots = {
  'ProviderContainer',
  'ProviderScope',
  'UncontrolledProviderScope',
};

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
    ..._findForbiddenDirectives(path, unit),
    ..._findForbiddenCode(path, folder, unit),
  ];
}

Iterable<String> _readImportedAddresses(CompilationUnit unit) sync* {
  for (final directive in unit.directives.whereType<ImportDirective>()) {
    yield directive.uri.stringValue ?? '';
    for (final configuration in directive.configurations) {
      yield configuration.uri.stringValue ?? '';
    }
  }
}

Iterable<String> _findForbiddenDirectives(
  String path,
  CompilationUnit unit,
) sync* {
  if (path.startsWith('data/api/generated/')) return;
  final generatedPart = path.split('/').last.replaceFirst('.dart', '.g.dart');
  for (final directive in unit.directives) {
    if (directive is ExportDirective) {
      yield '$path exports ${directive.uri.stringValue}: '
          'a file imports what it uses from where it is.';
    }
    if (directive is PartDirective &&
        directive.uri.stringValue != generatedPart) {
      yield '$path has the part ${directive.uri.stringValue}: '
          'only its generated $generatedPart may be one.';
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
    final isOfDatabase =
        path.startsWith('data/database/') &&
        _packagesOfDatabase.contains(address);
    return rule.packages.contains(address) || isOfDatabase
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
    if (token.type == TokenType.STRING) continue;
    final line = unit.lineInfo.getLocation(token.offset).lineNumber;
    if (folder == 'kitchen' && _isFloatingPoint(token)) {
      yield '$path:$line: ${token.lexeme} is or gives a floating point number. '
          'The Kitchen is exact.';
    }
    if (folder != 'app' && _riverpodRoots.contains(token.lexeme)) {
      yield '$path:$line: ${token.lexeme} is only in lib/app.';
    }
    if (token.lexeme == 'ignore' &&
        const {'.', '?.', '..', '?..'}.contains(token.previous?.lexeme)) {
      yield '$path:$line: a future that fails is not ignored.';
    }
    if (_handWrittenProviders.contains(token.lexeme)) {
      yield '$path:$line: a provider is made with @riverpod.';
    }
    if (path.startsWith('data/database/') &&
        const {'currentDate', 'currentDateAndTime'}.contains(token.lexeme)) {
      yield '$path:$line: the time is given to the database, not read by it.';
    }
    if (folder != 'platform' && _readsTheTime(token)) {
      yield '$path:$line: the time is read only in lib/platform.';
    }
  }
}

bool _isFloatingPoint(Token token) =>
    token.type == TokenType.DOUBLE ||
    const {'double', 'num', '/', '/='}.contains(token.lexeme) ||
    token.lexeme.toLowerCase().endsWith('todouble');

/// Finds `DateTime.now` and `DateTime.timestamp`, called or not, and the
/// shorthands `.now()` and `.timestamp()`, which have no name before the dot.
/// Finds `TimeOfDay.now` as well.
bool _readsTheTime(Token token) {
  final name = token.next!;
  if (token.lexeme != '.' ||
      !const {'now', 'timestamp'}.contains(name.lexeme)) {
    return false;
  }
  final before = token.previous!;
  if (const {'DateTime', 'TimeOfDay'}.contains(before.lexeme)) return true;
  final hasNameBefore =
      before.isIdentifier ||
      const {')', ']', '}', '!', '>', 'this', 'super'}.contains(before.lexeme);
  return !hasNameBefore && name.next!.lexeme == '(';
}
