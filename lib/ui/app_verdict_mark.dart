import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_person_dot.dart';
import 'package:kung_food/ui/app_verdict.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_parsing/path_parsing.dart';

/// A person's circle and the mark of what they thought, read as [readAs].
class AppVerdictMark extends StatelessWidget {
  const AppVerdictMark({
    required this.name,
    required this.tone,
    required this.verdict,
    required this.readAs,
    super.key,
  });

  final String name;
  final int tone;
  final AppVerdict verdict;
  final String readAs;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    Widget buildIcon(AppIcon icon, Color color) =>
        Icon(icon.data, size: 18, color: color);
    return Semantics(
      label: readAs,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPersonDot(name: name, tone: tone),
          const SizedBox(width: 6),
          switch (verdict) {
            AppVerdict.loved => CustomPaint(
              size: const Size.square(18),
              painter: _HeartPainter(colors.link),
            ),
            AppVerdict.liked => buildIcon(AppIcon.liked, colors.link),
            AppVerdict.tolerated => buildIcon(
              AppIcon.tolerated,
              colors.cautionInk,
            ),
            AppVerdict.refused => buildIcon(AppIcon.refused, colors.badInk),
          },
        ],
      ),
    );
  }
}

/// Fills the heart of the icons, whose font has outlines only.
class _HeartPainter extends CustomPainter {
  const _HeartPainter(this.colour);

  /// The outline on a 24 by 24 ground.
  static const _outline =
      'M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 '
      '9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2'
      '-3-5.5';

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final builder = _PathBuilder();
    writeSvgPathDataToPath(_outline, builder);
    canvas
      ..scale(size.width / 24)
      ..drawPath(builder.path..close(), Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_HeartPainter old) => old.colour != colour;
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
