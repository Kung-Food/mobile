import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/app/app_shell.dart';
import 'package:kung_food/app/open_kitchens.dart';
import 'package:kung_food/app/unread_page.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/features/connect/connect_screen.dart';
import 'package:kung_food/features/kitchens/kitchens_screen.dart';
import 'package:kung_food/features/shared/kitchen_list.dart';
import 'package:kung_food/features/shared/server_words.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Chooses between Connect, Kitchens and the tabs, and asks the servers when
/// the app starts and when it comes to the front.
class AppRoot extends ConsumerStatefulWidget {
  const AppRoot({super.key});

  @override
  ConsumerState<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends ConsumerState<AppRoot> {
  late final AppLifecycleListener _lifecycle;
  Future<void>? _starting;
  bool _hasResumed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(
        ref.read(kitchenListProvider).hasError
            ? _readAgainQuietly()
            : _hasResumed
            ? _refreshServers()
            : _startData(),
      ),
    );
    unawaited(_startData());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Takes up a sign-in that the app was stopped in, then asks the servers.
  /// One start runs at a time.
  Future<void> _startData() =>
      _starting ??= _runStart().whenComplete(() => _starting = null);

  Future<void> _runStart() async {
    if (!_hasResumed) await _resumeSignIn();
    if (mounted) await _refreshServers();
  }

  /// Takes up the sign-in, until that once comes to its end.
  Future<void> _resumeSignIn() async {
    final signIn = ref.read(signInRepositoryProvider);
    final toasts = AppToasts.of(context);
    try {
      final outcome = await signIn.resumeSignIn();
      _hasResumed = true;
      if (outcome != null) {
        final words = describeConnectOutcome(outcome);
        if (words != null) toasts.fail(words);
      }
    } on Object catch (error, stack) {
      _report(error, stack, 'while taking up a sign-in');
      // A list that cannot be read has its own page.
      if (mounted && ref.read(kitchenListProvider).hasValue) {
        toasts.fail(AppToasts.didNotWork);
      }
    }
  }

  Future<void> _refreshServers() async {
    final kitchens = ref.read(kitchenRepositoryProvider);
    try {
      await kitchens.refreshServers();
    } on Object catch (error, stack) {
      _report(error, stack, 'while asking the servers');
    }
  }

  /// Reads the list that could not be read, and starts again once it is.
  Future<void> _readAgain() async {
    ref.invalidate(kitchenListProvider);
    await ref.read(kitchenListProvider.future);
    if (mounted) await _startData();
  }

  /// Reads the list again where no button is there to report a failure.
  Future<void> _readAgainQuietly() async {
    try {
      await _readAgain();
    } on Object catch (error, stack) {
      _report(error, stack, 'while reading the kitchens again');
    }
  }

  void _report(Object error, StackTrace stack, String doing) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'kung_food',
          context: ErrorDescription(doing),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Pages over one kitchen must not cover the next, or the list without one.
    ref.listen(kitchenListProvider, (before, now) {
      final last = before?.value?.open;
      if (last != null && now.value?.open != last) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
    final read = ref.watch(kitchenListProvider);
    final list = read.value;
    if (list == null && read.hasError) {
      return UnreadPage(onTryAgain: _readAgain);
    }
    if (list == null) {
      return ColoredBox(color: AppLook.readColors(context).ground);
    }
    if (list.accounts.isEmpty) return const ConnectScreen(title: 'Kung Food');
    final open = list.open;
    if (open == null) {
      return KitchensScreen(onAddServer: () => openAddServer(context));
    }
    // Made anew for another kitchen, with every tab on its first page.
    return AppShell(key: ValueKey(open), kitchen: open);
  }
}
