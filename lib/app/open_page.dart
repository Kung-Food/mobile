import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kung_food/app/tab_page_route.dart';

/// Opens a page over the one the widget is on, in the same tab. Nothing waits
/// until it is closed.
void openPage(BuildContext context, WidgetBuilder builder) {
  unawaited(Navigator.of(context).push<void>(TabPageRoute(builder: builder)));
}
