import 'package:flutter/widgets.dart';
import 'package:kung_food/app/app.dart';
import 'package:kung_food/app/root_scope.dart';

void main() {
  runApp(createRootScope(child: const KungFoodApp()));
}
