import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/generated/app_colors.dart';

/// The text styles of the look.
class AppText {
  /// Makes the styles in the colours given.
  AppText(AppColors colors)
    : title = _buildHeading(30, FontWeight.w800, -0.025, 1.12, colors),
      section = _buildHeading(20, FontWeight.w700, -0.015, 1.2, colors),
      rowTitle = _buildHeading(18, FontWeight.w700, -0.01, 1.25, colors),
      sheetTitle = _buildHeading(26, FontWeight.w700, -0.015, 1.12, colors),
      body = _buildPlain(16, FontWeight.w400, colors.ink),
      strongBody = _buildPlain(16, FontWeight.w600, colors.ink),
      muted = _buildPlain(14, FontWeight.w400, colors.muted);

  /// Makes the styles in the colours where the widget is.
  static AppText read(BuildContext context) =>
      AppText(AppLook.readColors(context));

  /// The title of a page.
  final TextStyle title;

  /// The heading of a section.
  final TextStyle section;

  /// The name in a row with a picture.
  final TextStyle rowTitle;

  /// The title of a sheet.
  final TextStyle sheetTitle;

  final TextStyle body;
  final TextStyle strongBody;

  /// Small text that stands back.
  final TextStyle muted;

  /// Builds a heading style; the optical size follows the font size.
  static TextStyle _buildHeading(
    double size,
    FontWeight weight,
    double spacing,
    double height,
    AppColors colors,
  ) => TextStyle(
    fontFamily: 'Bricolage Grotesque',
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation('opsz', size)],
    letterSpacing: spacing * size,
    height: height,
    color: colors.ink,
  );

  /// Builds a style of running text.
  static TextStyle _buildPlain(double size, FontWeight weight, Color color) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 0,
        height: 1.4,
        color: color,
      );
}
