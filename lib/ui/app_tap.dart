import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Runs the work of a tap for a control: the control is off while it runs,
/// shows a spinner when it takes long, and a failure is reported and told.
class AppTap extends StatefulWidget {
  const AppTap({required this.onTap, required this.builder, super.key});

  final Future<void> Function()? onTap;

  /// Builds the control; [run] is null while it is off.
  final Widget Function(
    BuildContext context,
    VoidCallback? run, {
    required bool isSpinning,
  })
  builder;

  @override
  State<AppTap> createState() => _AppTapState();
}

class _AppTapState extends State<AppTap> {
  bool _isRunning = false;
  bool _isSpinning = false;
  Timer? _spinnerDelay;

  /// Does the work of the tap, unless it is already being done.
  Future<void> _runTap() async {
    final onTap = widget.onTap;
    if (_isRunning || onTap == null) return;
    // Taken now: this widget may be gone when the work is done.
    final toasts = AppToasts.of(context);
    setState(() => _isRunning = true);
    _spinnerDelay = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => _isSpinning = true),
    );
    try {
      await onTap();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'kung_food',
          context: ErrorDescription('while doing the work of a tap'),
        ),
      );
      toasts.fail(AppToasts.didNotWork);
    } finally {
      _spinnerDelay?.cancel();
      if (mounted) {
        setState(() {
          _isRunning = false;
          _isSpinning = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _spinnerDelay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    widget.onTap == null || _isRunning ? null : () => unawaited(_runTap()),
    isSpinning: _isSpinning,
  );
}
