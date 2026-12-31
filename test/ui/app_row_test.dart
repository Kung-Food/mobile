import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_row.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('a row that opens something has a chevron, is one node and is at '
      'least 52 high', (tester) async {
    var opened = 0;
    await pumpInApp(
      tester,
      Column(
        children: [
          AppRow(
            title: 'Basmati rice',
            subtitle: 'Cupboard',
            trailing: const Text('Have'),
            onOpen: () => opened++,
          ),
        ],
      ),
    );

    expect(find.byIcon(AppIcon.open.data), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppRow)).height,
      greaterThanOrEqualTo(52),
    );
    expect(
      tester.getSemantics(find.text('Basmati rice')),
      isSemantics(
        label: 'Basmati rice\nCupboard\nHave',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Basmati rice'));
    expect(opened, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('a row that opens nothing has no chevron', (tester) async {
    await pumpInApp(tester, const AppRow(title: 'Flour'));

    expect(find.byIcon(AppIcon.open.data), findsNothing);
    expect(tester.getSize(find.byType(AppRow)).height, 52);
  });
}
