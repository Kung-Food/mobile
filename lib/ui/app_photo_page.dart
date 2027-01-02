import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_heading.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_refresh.dart';
import 'package:kung_food/ui/app_tabs.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A page under a photo that goes from edge to edge and up as the page
/// scrolls, leaving a bar with the back button and the title. Tabs stay under
/// that bar.
class AppPhotoPage extends StatefulWidget {
  const AppPhotoPage({
    required this.title,
    required this.photo,
    required this.onRefresh,
    required this.head,
    this.tabs = const [],
    this.currentTab = 0,
    this.onSelectTab,
    this.body = const [],
    super.key,
  });

  final String title;

  /// Fills the top of the page.
  final Widget photo;

  final Future<void> Function() onRefresh;

  /// What stands between the photo and the tabs.
  final List<Widget> head;

  /// The names of the tabs, none for a page without.
  final List<String> tabs;
  final int currentTab;
  final ValueChanged<int>? onSelectTab;

  /// What stands under the tabs.
  final List<Widget> body;

  @override
  State<AppPhotoPage> createState() => _AppPhotoPageState();
}

class _AppPhotoPageState extends State<AppPhotoPage> {
  static const _barHeight = 56.0;

  final GlobalKey _tabsKey = GlobalKey();

  /// Shows a tab, from its top when the tabs are at the bar.
  void _selectTab(int tab, double bar) {
    final sliver = _tabsKey.currentContext?.findRenderObject() as RenderSliver?;
    final controller = PrimaryScrollController.of(context);
    if (sliver != null && controller.hasClients) {
      final atBar = sliver.constraints.precedingScrollExtent - bar;
      if (controller.offset > atBar) controller.jumpTo(atBar);
    }
    widget.onSelectTab?.call(tab);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colors = AppLook.readColors(context);
    final screen = MediaQuery.sizeOf(context);
    final status = MediaQuery.paddingOf(context).top;
    final bar = status + _barHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppLook.styleBottom(brightness),
      child: Scaffold(
        backgroundColor: colors.ground,
        body: LayoutBuilder(
          // With little height, as with a keyboard over a phone on its side,
          // pinned tabs would leave nothing to read.
          builder: (context, constraints) => AppRefresh(
            onRefresh: widget.onRefresh,
            edgeOffset: status,
            child: CustomScrollView(
              // The status bar and the shell scroll the primary view to the top.
              primary: true,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PhotoHeader(
                    title: widget.title,
                    photo: widget.photo,
                    status: status,
                    height: status + (screen.width > 600 ? 260 : 190),
                    barHeight: bar,
                  ),
                ),
                SliverSafeArea(
                  top: false,
                  bottom: false,
                  sliver: SliverToBoxAdapter(
                    child: _centreContent(widget.head),
                  ),
                ),
                if (widget.tabs.isNotEmpty)
                  _buildTabs(bar, isPinned: constraints.maxHeight - bar >= 320),
                SliverSafeArea(
                  top: false,
                  sliver: SliverToBoxAdapter(
                    // A short tab leaves the tabs where they are.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            widget.tabs.isEmpty ||
                                constraints.maxHeight - bar < 320
                            ? 0
                            : constraints.maxHeight - bar - 48,
                      ),
                      child: _centreContent(widget.body, bottom: 24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the tabs, which stay under the bar when they are [isPinned].
  Widget _buildTabs(double bar, {required bool isPinned}) {
    final tabs = AppTabs(
      labels: widget.tabs,
      current: widget.currentTab,
      onSelect: (tab) => _selectTab(tab, bar),
    );
    return isPinned
        ? PinnedHeaderSliver(key: _tabsKey, child: tabs)
        : SliverToBoxAdapter(key: _tabsKey, child: tabs);
  }

  Widget _centreContent(List<Widget> children, {double bottom = 0}) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class _PhotoHeader extends SliverPersistentHeaderDelegate {
  const _PhotoHeader({
    required this.title,
    required this.photo,
    required this.status,
    required this.height,
    required this.barHeight,
  });

  final String title;
  final Widget photo;
  final double status;
  final double height;
  final double barHeight;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => barHeight;

  @override
  bool shouldRebuild(_PhotoHeader oldDelegate) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final colors = AppLook.readColors(context);
    final isBar = shrinkOffset >= height - barHeight;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Over a photo the top is darkened, and the status bar is light.
    final isLight = !isBar || isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        statusBarBrightness: isLight ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isLight ? Brightness.light : Brightness.dark,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minHeight: height,
              maxHeight: height,
              child: photo,
            ),
          ),
          if (!isBar)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: status + 24,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x99000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.ground,
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(left: 64, right: 16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      header: true,
                      child: AppHeading(
                        title,
                        style: AppText.read(context).rowTitle,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (ModalRoute.of(context)?.canPop ?? false)
            Positioned(
              left: 8 + MediaQuery.paddingOf(context).left,
              top: status + 4,
              child: _buildBack(context),
            ),
        ],
      ),
    );
  }

  /// Builds the round button that stands on the photo.
  Widget _buildBack(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: 'Back',
    onTap: () => Navigator.of(context).maybePop(),
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkResponse(
        onTap: () => Navigator.of(context).maybePop(),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: AppLook.readColors(context).surface,
                shape: const CircleBorder(),
                shadows: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 6),
                ],
              ),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(
                  AppIcon.back.data,
                  size: 24,
                  color: AppLook.readColors(context).ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
