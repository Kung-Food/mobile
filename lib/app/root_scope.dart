import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Creates the scope that holds the providers of the whole app. A provider
/// that fails is not run again by itself: sync and the queue decide that.
ProviderScope createRootScope({
  required Widget child,
  List<Override> overrides = const [],
}) => ProviderScope(retry: _neverRetry, overrides: overrides, child: child);

Duration? _neverRetry(int retryCount, Object error) => null;
