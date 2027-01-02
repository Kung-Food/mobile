import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:material_ui/material_ui.dart';

/// Does the work of a pull down from the top of [child], and reports and tells
/// a failure.
class AppRefresh extends StatelessWidget {
  const AppRefresh({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// How far down the spinner starts, past what stands over the top.
  final double edgeOffset;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return RefreshIndicator(
      color: colors.ink,
      backgroundColor: colors.surface,
      edgeOffset: edgeOffset,
      onRefresh: () => _doWork(context),
      child: child,
    );
  }

  Future<void> _doWork(BuildContext context) async {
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
