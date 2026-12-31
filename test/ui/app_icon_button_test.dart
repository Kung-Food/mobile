import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('it is 48 square, has its name for a screen reader and does its '
      'work', (tester) async {
    var runs = 0;
    await pumpInApp(
      tester,
      Center(
        child: AppIconButton(
          icon: AppIcon.add,
          label: 'Add a food',
          onTap: () async => runs++,
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppIconButton)), const Size(48, 48));
    await tester.tap(find.bySemanticsLabel('Add a food'));
    expect(runs, 1);
    await tester.pumpAndSettle();
  });
}
