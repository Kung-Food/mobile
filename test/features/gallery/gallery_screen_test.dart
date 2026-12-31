import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/features/gallery/gallery_screen.dart';
import 'package:kung_food/ui/cover/app_cover.dart';
import 'package:kung_food/ui/cover/choose_cover.dart';
import 'package:kung_food/ui/generated/cover_drawings.dart';

import '../../support/load_fonts.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('the gallery has every drawing of a cover', (tester) async {
    await pumpInApp(tester, const GalleryScreen());

    final drawn = tester
        .widgetList<AppCover>(find.byType(AppCover, skipOffstage: false))
        .map((cover) => chooseCover(cover.title).drawing)
        .toSet();

    expect(drawn, coverDrawings.keys.toSet());
  });

  testWidgets('with very large text no caption, row or colour name breaks in '
      'a word that the width of the page would hold', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpInApp(tester, const GalleryScreen());

    const pageWidth = 320 - 32;
    final texts = [
      'Friday surprise',
      'Mushroom risotto',
      'Chicken traybake',
      'Lemon curd',
      'Cupboard',
      'Freezer',
      'Spinach',
      'ground',
      'onPicture',
      'surface',
      'primary',
    ];
    final broken = <String>[];
    for (final words in texts) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(words).first,
      );
      var start = 0;
      for (final word in words.split(' ')) {
        final lines = paragraph
            .getBoxesForSelection(
              TextSelection(
                baseOffset: start,
                extentOffset: start + word.length,
              ),
            )
            .map((box) => box.top)
            .toSet();
        start += word.length + 1;
        final painter = TextPainter(
          text: TextSpan(text: word, style: paragraph.text.style),
          textScaler: paragraph.textScaler,
          textDirection: TextDirection.ltr,
        )..layout();
        if (lines.length > 1 && painter.width <= pageWidth) broken.add(word);
        painter.dispose();
      }
    }

    expect(broken, isEmpty);
  });
}
