import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/app/open_page.dart';
import 'package:kung_food/app/placeholder_page.dart';
import 'package:kung_food/app/server_notices.dart';
import 'package:kung_food/app/shell_tab.dart';
import 'package:kung_food/app/tab_page_route.dart';
import 'package:kung_food/app/tab_scope.dart';
import 'package:kung_food/app/tonight_page.dart';
import 'package:kung_food/data/recipes/recipe_opener.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/features/recipe/recipe_screen.dart';
import 'package:kung_food/features/recipes/recipes_screen.dart';
import 'package:kung_food/features/shared/recipe_link.dart';
import 'package:kung_food/features/shared/recipe_opening.dart';
import 'package:kung_food/ui/app_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The five tabs, each with its own pages, which are kept while another tab is
/// shown.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.kitchen, super.key});

  final Kitchen kitchen;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final Map<ShellTab, GlobalKey<NavigatorState>> _navigators = {
    for (final tab in ShellTab.values) tab: GlobalKey<NavigatorState>(),
  };

  /// The tabs that have something of their own for back to do.
  final Set<ShellTab> _tabsWithBack = {};

  ShellTab _current = ShellTab.tonight;
  ModalRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: _current == ShellTab.tonight && !_tabsWithBack.contains(_current),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _goBack();
    },
    child: Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _current.index,
              children: [for (final tab in ShellTab.values) _buildTab(tab)],
            ),
          ),
          const ServerNotices(),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        tabs: [
          for (final tab in ShellTab.values) (icon: tab.icon, label: tab.title),
        ],
        current: _current.index,
        onSelect: (index) => _selectTab(ShellTab.values[index]),
      ),
    ),
  );

  /// Builds the pages of one tab. What their navigator says about back stops
  /// here, so that Android hears only what the shell will do.
  Widget _buildTab(ShellTab tab) =>
      NotificationListener<NavigationNotification>(
        onNotification: (notification) {
          _rememberBack(tab, canHandle: notification.canHandlePop);
          return true;
        },
        child: TabScope(
          isShown: () => _current == tab && (_route?.isCurrent ?? true),
          child: Navigator(
            key: _navigators[tab],
            onGenerateRoute: (settings) => TabPageRoute<void>(
              settings: settings,
              builder: (context) => _buildFirstPage(tab),
            ),
          ),
        ),
      );

  /// Builds the first page of a tab.
  Widget _buildFirstPage(ShellTab tab) => switch (tab) {
    ShellTab.tonight => TonightPage(kitchen: widget.kitchen),
    ShellTab.recipes => RecipesScreen(
      kitchen: widget.kitchen,
      onOpenRecipe: _openRecipe,
    ),
    _ => PlaceholderPage(title: tab.title),
  };

  /// Opens a recipe's page, and has the opening told and its photo kept.
  void _openRecipe(BuildContext context, RecipeLink link) {
    unawaited(
      openRecipeAndReport(
        ref.read(recipeOpenerProvider),
        widget.kitchen,
        link.id,
      ),
    );
    openPage(
      context,
      (_) => RecipeScreen(
        kitchen: widget.kitchen,
        recipeId: link.id,
        title: link.title,
        startScale: link.startScale,
        onOpenRecipe: _openRecipe,
      ),
    );
  }

  /// Notes whether back has something to do in a tab.
  void _rememberBack(ShellTab tab, {required bool canHandle}) {
    if (_tabsWithBack.contains(tab) == canHandle) return;
    setState(
      () => canHandle ? _tabsWithBack.add(tab) : _tabsWithBack.remove(tab),
    );
  }

  /// Goes back in the tab, or from a tab's first page to Tonight.
  void _goBack() {
    if (_tabsWithBack.contains(_current)) {
      unawaited(_navigators[_current]!.currentState!.maybePop());
    } else {
      setState(() => _current = ShellTab.tonight);
    }
  }

  /// Shows a tab. On the one shown it goes back to its first page, and from
  /// there to the top.
  void _selectTab(ShellTab tab) {
    if (tab != _current) {
      setState(() => _current = tab);
      return;
    }
    final navigator = _navigators[tab]!.currentState!;
    if (!navigator.canPop()) {
      _scrollToTop(navigator);
      return;
    }
    var refuses = false;
    navigator.popUntil((route) {
      refuses =
          !route.isFirst &&
          route.popDisposition == RoutePopDisposition.doNotPop;
      return route.isFirst || refuses;
    });
    // As back does: the page is told, and decides.
    if (refuses) unawaited(navigator.maybePop());
  }

  /// Scrolls the page on top of a navigator to its top.
  void _scrollToTop(NavigatorState navigator) {
    // Nothing is popped: this is how a navigator tells its top route.
    ModalRoute<Object?>? top;
    navigator.popUntil((route) {
      if (route is ModalRoute) top = route;
      return true;
    });
    final page = top?.subtreeContext;
    if (page == null) return;
    final controller = PrimaryScrollController.maybeOf(page);
    if (controller == null || !controller.hasClients) return;
    unawaited(
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    );
  }
}
