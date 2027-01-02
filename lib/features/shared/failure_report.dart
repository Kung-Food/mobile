import 'package:flutter/widgets.dart';

/// Waits for work that no screen waits for, and reports its failure, which is
/// shown nowhere.
Future<void> reportFailure(Future<void> work, {required String doing}) async {
  try {
    await work;
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'kung_food',
        context: ErrorDescription(doing),
      ),
    );
  }
}
