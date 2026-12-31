import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Carries the colours of the look in a theme, so a part of the screen can be
/// given others.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette(this.colors);

  final AppColors colors;

  @override
  AppPalette copyWith({AppColors? colors}) => AppPalette(colors ?? this.colors);

  @override
  AppPalette lerp(AppPalette? other, double t) => other == null
      ? this
      : AppPalette(AppColors.lerp(colors, other.colors, t));
}
