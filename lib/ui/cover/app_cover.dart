import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/cover/choose_cover.dart';
import 'package:kung_food/ui/generated/cover_drawings.dart';
import 'package:path_parsing/path_parsing.dart';

/// The drawing that stands for a recipe with no photo. Its ground fills
/// the box, with the whole drawing in the middle. A screen reader is not told
/// of it.
class AppCover extends StatelessWidget {
  const AppCover({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final cover = chooseCover(title);
    return CustomPaint(
      size: const Size(160, 120),
      painter: _CoverPainter(cover.drawing, cover.colour),
    );
  }
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.drawing, this.colour);

  final String drawing;
  final String colour;

  @override
  void paint(Canvas canvas, Size size) {
    final colours = coverColours[colour]!;
    final shapes = coverDrawings[drawing]!;
    final box = Offset.zero & size;
    canvas.drawRect(box, Paint()..color = colours.ground);

    final scale = min(size.width / 160, size.height / 120);
    canvas
      ..save()
      ..clipRect(box)
      ..translate(
        (size.width - 160 * scale) / 2,
        (size.height - 120 * scale) / 2,
      )
      ..scale(scale);
    final line = Paint()
      ..color = colours.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (x, y, radius) in shapes.circles) {
      canvas.drawCircle(Offset(x, y), radius, line);
    }
    for (final data in shapes.paths) {
      final path = _PathBuilder();
      writeSvgPathDataToPath(data, path);
      canvas.drawPath(path.path, line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverPainter old) =>
      old.drawing != drawing || old.colour != colour;
}

/// Builds a [Path] from the parts of an SVG path.
class _PathBuilder extends PathProxy {
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}
