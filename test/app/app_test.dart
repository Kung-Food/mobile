import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/app.dart';

void main() {
  testWidgets('the app starts and shows its name', (tester) async {
    await tester.pumpWidget(const KungFoodApp());

    expect(find.text('Kung Food'), findsOneWidget);
  });
}
