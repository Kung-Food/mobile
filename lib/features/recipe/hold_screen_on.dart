import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/features/recipe/screen_holds.dart';

/// Holds the screen on while [child] is on it: not under another page, in a
/// tab that is not shown, or with the app in the background.
class HoldScreenOn extends ConsumerStatefulWidget {
  const HoldScreenOn({required this.isWanted, required this.child, super.key});

  /// Whether there is something on the page to hold the screen on for.
  final bool isWanted;

  final Widget child;

  @override
  ConsumerState<HoldScreenOn> createState() => _HoldScreenOnState();
}

class _HoldScreenOnState extends ConsumerState<HoldScreenOn> {
  late final ScreenHolds _holds = ref.read(screenHoldsProvider);
  late final AppLifecycleListener _lifecycle;
  AppLifecycleState? _state = WidgetsBinding.instance.lifecycleState;
  bool _isSeen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _state = state;
        _followPage();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A hidden tab of an IndexedStack is not visible; a covered page has no
    // ticker.
    _isSeen = Visibility.of(context) && TickerMode.valuesOf(context).enabled;
    _followPage();
  }

  @override
  void didUpdateWidget(HoldScreenOn oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followPage();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _holds.releaseFor(this);
    super.dispose();
  }

  void _followPage() {
    final isInFront = switch (_state) {
      null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => false,
    };
    if (widget.isWanted && _isSeen && isInFront) {
      _holds.holdFor(this);
    } else {
      _holds.releaseFor(this);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
