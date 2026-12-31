import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/cover/app_cover.dart';
import 'package:kung_food/ui/generated/cover_drawings.dart';

void main() {
  Future<void> pumpCover(WidgetTester tester, Size size) => tester.pumpWidget(
    Center(
      child: SizedBox.fromSize(
        size: size,
        child: const AppCover(title: 'Lemon cake'),
      ),
    ),
  );

  testWidgets('the ground fills the box and the whole drawing is in the '
      'middle of it', (tester) async {
    const scale = 320 / 160;
    await pumpCover(tester, const Size(320, 320));

    expect(
      find.byType(CustomPaint),
      paints
        ..rect(
          rect: const Rect.fromLTWH(0, 0, 320, 320),
          color: coverColours['citrus']!.ground,
        )
        ..something((method, arguments) {
          if (method != #translate) return false;
          expect(arguments[0], 0);
          expect(arguments[1], moreOrLessEquals((320 - 120 * scale) / 2));
          return true;
        })
        ..scale(x: scale)
        ..circle(x: 80, y: 60, radius: 38, color: coverColours['citrus']!.ink)
        ..circle(x: 80, y: 60, radius: 31)
        ..path(color: coverColours['citrus']!.ink, style: PaintingStyle.stroke),
    );
  });
}
