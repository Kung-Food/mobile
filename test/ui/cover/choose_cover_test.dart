import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/cover/choose_cover.dart';

void main() {
  final file = File('server_files/src/fixtures/recipe-covers.json');
  final fixture = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final rows = (fixture['rows'] as List<dynamic>).cast<Map<String, dynamic>>();

  for (final row in rows) {
    final title = row['title'] as String;
    test('"$title" has the drawing and colour of the web app', () {
      expect(chooseCover(title), (
        drawing: row['drawing'],
        colour: row['colour'],
      ));
    });
  }
}
