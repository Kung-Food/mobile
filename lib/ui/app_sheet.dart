import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_heading.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a sheet from the bottom, over the tab bar. Its X, a swipe down, a tap
/// beside it and back close it. Nothing waits until it is closed.
void openAppSheet(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  String? description,
  WidgetBuilder? foot,
}) {
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0x00000000),
      barrierColor: const Color.fromRGBO(19, 26, 22, 0.4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(maxWidth: 576),
      builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppLook.styleBottom(Theme.of(context).brightness),
        child: _AppSheet(
          title: title,
          description: description,
          builder: builder,
          foot: foot,
        ),
      ),
    ),
  );
}

class _AppSheet extends StatelessWidget {
  const _AppSheet({
    required this.title,
    required this.builder,
    this.description,
    this.foot,
  });

  final String title;
  final String? description;
  final WidgetBuilder builder;
  final WidgetBuilder? foot;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final homeIndicator = MediaQuery.paddingOf(context).bottom;
    final screen = MediaQuery.sizeOf(context).height;
    // Read here, so that an open sheet follows the phone to dark.
    return Material(
      color: colors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = max(
            0.0,
            min(screen * 0.9, constraints.maxHeight - keyboard),
          );
          return Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: height * 0.4),
                    child: _PullToClose(child: _buildHeader(context)),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        20 + (foot == null ? homeIndicator : 0),
                      ),
                      child: Builder(builder: builder),
                    ),
                  ),
                  if (foot case final foot?)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: colors.line)),
                      ),
                      // It scrolls too, so that it never pushes the rest off.
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: height * 0.4),
                        child: SingleChildScrollView(
                          primary: false,
                          padding: EdgeInsets.fromLTRB(
                            20,
                            12,
                            20,
                            max(12, homeIndicator),
                          ),
                          child: Builder(builder: foot),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the title, the line under it and the X.
  Widget _buildHeader(BuildContext context) {
    final text = AppText.read(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: AppHeading(title, style: text.sheetTitle),
                ),
                if (description case final description?)
                  Text(description, style: text.muted),
              ],
            ),
          ),
          AppIconButton(
            icon: AppIcon.close,
            label: 'Close',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

/// Scrolls the header of a sheet when it is taller than its share. A pull down
/// from its top then closes the sheet, which cannot see that drag.
class _PullToClose extends StatefulWidget {
  const _PullToClose({required this.child});

  final Widget child;

  @override
  State<_PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<_PullToClose> {
  static const _farEnough = 40.0;
  static const _fastEnough = 700.0;

  /// How far the finger is below where the header is at its top.
  double _pulled = 0;

  /// Whether a hand moves the header. A screen reader's scroll has no kind.
  bool _isByHand = false;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _followPull(notification);
          return false;
        },
        // The phone takes a touch away. Flutter ends the drag as if it was let
        // go, just after this.
        child: Listener(
          onPointerCancel: (_) => _pulled = 0,
          child: SingleChildScrollView(
            primary: false,
            physics: const ClampingScrollPhysics(),
            child: widget.child,
          ),
        ),
      );

  /// Adds up a drag, and closes the sheet when the finger lets go far or fast
  /// enough. A drag that a closing sheet cuts off has no details at its end.
  void _followPull(ScrollNotification notification) {
    switch (notification) {
      case ScrollStartNotification(:final metrics, :final dragDetails):
        _pulled = -metrics.pixels;
        _isByHand = dragDetails?.kind != null;
      case ScrollUpdateNotification(dragDetails: _?, :final scrollDelta?):
        _pulled -= scrollDelta;
      case OverscrollNotification(dragDetails: _?, :final overscroll):
        _pulled -= overscroll;
      case ScrollEndNotification(:final dragDetails?) when _isByHand:
        final speed = dragDetails.primaryVelocity ?? 0;
        final isEnough = speed.abs() > _fastEnough
            ? speed > 0 && _pulled > 0
            : _pulled > _farEnough;
        if (isEnough && (ModalRoute.isCurrentOf(context) ?? false)) {
          unawaited(Navigator.of(context).maybePop());
        }
      default:
    }
  }
}
