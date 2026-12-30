import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Creates the scope that holds the providers of the whole app. A provider
/// that fails is not run again by itself: sync and the queue decide that.
ProviderScope createRootScope({required Widget child}) =>
    ProviderScope(retry: _neverRetry, child: child);

Duration? _neverRetry(int retryCount, Object error) => null;
