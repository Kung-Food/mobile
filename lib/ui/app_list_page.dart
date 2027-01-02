import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_page_frame.dart';
import 'package:kung_food/ui/app_page_header.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:material_ui/material_ui.dart';

/// A page with a list that is built as it scrolls, under a title and what
/// stands above the list. A pull down from the top does the work of
/// [onRefresh]. The rows go from edge to edge, at most 640 wide.
class AppListPage extends StatelessWidget {
  const AppListPage({
    required this.title,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    required this.onRefresh,
    super.key,
  });

  final String title;

  /// What stands between the title and the list.
  final List<Widget> header;

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return AppPageFrame(
      child: RefreshIndicator(
        color: colors.ink,
        backgroundColor: colors.surface,
        onRefresh: () => _refreshList(context),
        child: CustomScrollView(
          // The status bar and the shell scroll the primary view to the top.
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: _centreContent(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(title: title),
                      const SizedBox(height: 8),
                      ...header,
                    ],
                  ),
                ),
              ),
            ),
            if (itemCount > 0)
              SliverToBoxAdapter(
                child: _centreContent(Divider(height: 1, color: colors.line)),
              ),
            SliverList.builder(
              itemCount: itemCount,
              itemBuilder: (context, index) =>
                  _centreContent(itemBuilder(context, index)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _centreContent(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );

  /// Does the work of a pull, and reports and tells a failure.
  Future<void> _refreshList(BuildContext context) async {
    final toasts = AppToasts.of(context);
    try {
      await onRefresh();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'kung_food',
          context: ErrorDescription('while doing the work of a pull'),
        ),
      );
      toasts.fail(AppToasts.didNotWork);
    }
  }
}
