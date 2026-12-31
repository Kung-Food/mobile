import 'package:kung_food/app/tab_scope.dart';
import 'package:material_ui/material_ui.dart';

/// A page of a tab. It takes no back gesture while it is not on the screen:
/// Android offers the gesture to every page that is kept alive.
class TabPageRoute<T> extends MaterialPageRoute<T> {
  TabPageRoute({required super.builder, super.settings});

  @override
  bool get popGestureEnabled =>
      super.popGestureEnabled &&
      (navigator?.context
              .getInheritedWidgetOfExactType<TabScope>()
              ?.isShown() ??
          true);
}
