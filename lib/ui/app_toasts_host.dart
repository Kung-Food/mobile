import 'dart:async';
import 'dart:math';

import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_toast.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:kung_food/ui/app_toasts_scope.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the messages over everything below it, and takes each away when its
/// time is up. It belongs above the navigator, so that a message is over a
/// sheet too.
class AppToastsHost extends StatefulWidget {
  const AppToastsHost({required this.child, super.key});

  final Widget child;

  @override
  State<AppToastsHost> createState() => _AppToastsHostState();
}

class _AppToastsHostState extends State<AppToastsHost> {
  final AppToasts _toasts = AppToasts();
  Timer? _timer;
  int? _timedId;
  bool _waitsForClosing = false;
  bool _isFading = false;
  bool _hasScreenReader = false;

  @override
  void initState() {
    super.initState();
    _toasts.addListener(() => setState(_followMessage));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hasScreenReader = MediaQuery.accessibleNavigationOf(context);
    _followMessage();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _toasts.dispose();
    super.dispose();
  }

  /// Starts the time of a new message. With a screen reader on, an offer to
  /// undo waits until it is closed.
  void _followMessage() {
    final toast = _toasts.current;
    final waits = _hasScreenReader && toast?.undo != null;
    if (toast?.id == _timedId && waits == _waitsForClosing) return;
    _timedId = toast?.id;
    _waitsForClosing = waits;
    _isFading = false;
    _timer?.cancel();
    if (toast == null || waits) return;
    final seconds = toast.isFailure || toast.undo != null ? 8 : 5;
    _timer = Timer(
      Duration(seconds: seconds),
      () => setState(() => _isFading = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bar = _toasts.bottomRoom > 0
        ? _toasts.bottomRoom
        : media.padding.bottom;
    final bottom = max(media.viewInsets.bottom, bar) + 8;
    return AppToastsScope(
      toasts: _toasts,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_toasts.current case final toast?)
            Positioned(
              key: ValueKey(toast.id),
              left: 12,
              right: 12,
              bottom: bottom,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 576,
                    // Only very large text makes it this tall; then it
                    // scrolls.
                    maxHeight: max(
                      0,
                      media.size.height - media.padding.top - bottom,
                    ),
                  ),
                  child: AnimatedOpacity(
                    opacity: _isFading ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    onEnd: () {
                      if (_isFading) _toasts.close(toast);
                    },
                    child: Dismissible(
                      key: ValueKey(toast.id),
                      onDismissed: (_) => _toasts.close(toast),
                      child: _buildCard(context, toast),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the card that holds one message.
  Widget _buildCard(BuildContext context, AppToast toast) {
    final colors = AppLook.readColors(context);
    final (background, ink, border) = toast.isFailure
        ? (colors.badBg, colors.badInk, colors.badLine)
        : (colors.surface, colors.ink, colors.edge);
    final undo = toast.undo == null
        ? null
        : AppButton(
            label: 'Undo',
            variant: AppButtonVariant.secondary,
            onTap: () => _toasts.runUndo(toast),
          );
    // Large text leaves no room for it beside the words.
    final undoIsBelow = MediaQuery.textScalerOf(context).scale(10) >= 15;
    // Below the host's own context, so the buttons find the messages.
    return Builder(
      builder: (context) => Material(
        color: background,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
          child: Row(
            children: [
              if (toast.isFailure) ...[
                Icon(AppIcon.warning.data, color: ink),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Text(
                          toast.words,
                          style: AppText.read(context).body
                              .copyWith(color: ink),
                        ),
                      ),
                      if (undo != null && undoIsBelow)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: undo,
                        ),
                    ],
                  ),
                ),
              ),
              if (undo != null && !undoIsBelow) ...[
                const SizedBox(width: 8),
                undo,
              ],
              AppIconButton(
                icon: AppIcon.close,
                label: 'Close',
                onTap: () async => _toasts.close(toast),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
