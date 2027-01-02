import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/app/app_shell.dart';
import 'package:kung_food/app/open_kitchens.dart';
import 'package:kung_food/app/unread_page.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/recipes/recipe_syncer.dart';
import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/features/connect/connect_screen.dart';
import 'package:kung_food/features/kitchens/kitchens_screen.dart';
import 'package:kung_food/features/shared/kitchen_list.dart';
import 'package:kung_food/features/shared/photo_fetching.dart';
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
  bool _hasDeletedStale = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(
        ref.read(kitchenListProvider).hasError
            ? _readAgainQuietly()
            : _hasResumed
            ? _refreshData()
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
    // Not while a sign-in that waits may be adding an account.
    if (mounted && _hasResumed && !_hasDeletedStale) {
      await _deleteStaleDatabases();
    }
    if (mounted) await _refreshData();
  }

  /// Asks the servers, and syncs both what the phone has listed and then what
  /// they have. A slow server so holds no other up.
  Future<void> _refreshData() async {
    unawaited(_syncRecipes());
    await _refreshServers();
    if (mounted) await _syncRecipes();
  }

  Future<void> _deleteStaleDatabases() async {
    final kitchens = ref.read(kitchenRepositoryProvider);
    try {
      await kitchens.deleteStaleDatabases();
      _hasDeletedStale = true;
    } on Object catch (error, stack) {
      _report(error, stack, 'while deleting old databases');
    }
  }

  Future<void> _syncRecipes() async {
    final syncer = ref.read(recipeSyncerProvider);
    try {
      await syncer.syncAll();
    } on Object catch (error, stack) {
      _report(error, stack, 'while syncing the recipes');
    }
    unawaited(fetchPhotosAndReport(syncer));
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
      // Not the first read of the list: the start syncs of itself.
      final (was, list) = (before?.value, now.value);
      if (was == null || list == null) return;
      final isNewlyDue = list.listDueKitchens().any((it) => !was.isDue(it));
      if (isNewlyDue || (list.open != null && list.open != was.open)) {
        unawaited(_syncRecipes());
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
