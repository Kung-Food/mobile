import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_palette.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Kung Food's look.
class AppLook {
  static bool _isPrepared = false;

  /// Builds the theme of the app from a set of colours, so that nothing in it
  /// keeps a colour of Material's own. Pages move as the phone does by
  /// default: iOS slides with a swipe back, Android has predictive back.
  static ThemeData buildTheme(AppColors colors, Brightness brightness) {
    final text = AppText(colors);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.accentSoft,
      onPrimaryContainer: colors.accentSoftInk,
      secondary: colors.primary,
      onSecondary: colors.onPrimary,
      secondaryContainer: colors.accentSoft,
      onSecondaryContainer: colors.accentSoftInk,
      tertiary: colors.link,
      onTertiary: colors.surface,
      tertiaryContainer: colors.accentSoft,
      onTertiaryContainer: colors.accentSoftInk,
      error: colors.badInk,
      onError: colors.badBg,
      errorContainer: colors.badBg,
      onErrorContainer: colors.badInk,
      surface: colors.surface,
      onSurface: colors.ink,
      onSurfaceVariant: colors.muted,
      surfaceDim: colors.sunken,
      surfaceBright: colors.surface,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.sunken,
      surfaceContainerHighest: colors.sunken,
      surfaceTint: const Color(0x00000000),
      inverseSurface: colors.ink,
      onInverseSurface: colors.surface,
      inversePrimary: colors.accentSoft,
      outline: colors.lineStrong,
      outlineVariant: colors.line,
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: 'Inter',
      textTheme: TextTheme(
        bodyLarge: text.body,
        bodyMedium: text.body,
        bodySmall: text.muted,
        titleLarge: text.section,
        titleMedium: text.strongBody,
        labelLarge: text.strongBody,
      ),
      scaffoldBackgroundColor: colors.ground,
      canvasColor: colors.surface,
      dividerColor: colors.line,
      iconTheme: IconThemeData(color: colors.ink, size: 20),
      splashFactory: InkRipple.splashFactory,
      splashColor: colors.ink.withValues(alpha: 0.1),
      highlightColor: colors.ink.withValues(alpha: 0.06),
      hoverColor: colors.ink.withValues(alpha: 0.06),
      focusColor: colors.ink.withValues(alpha: 0.12),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.link,
        selectionColor: colors.accentSoft,
        selectionHandleColor: colors.link,
      ),
      extensions: [AppPalette(colors)],
    );
  }

  /// Reads the colours of the look where the widget is.
  static AppColors readColors(BuildContext context) =>
      Theme.of(context).extension<AppPalette>()!.colors;

  /// Makes the style of Android's buttons at the bottom of the screen, over a
  /// part of the app that is light or dark.
  static SystemUiOverlayStyle styleBottom(Brightness ground) =>
      SystemUiOverlayStyle(
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: ground == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      );

  /// Does once what the look needs before the first frame: the licences of
  /// the fonts and icons go among the app's, the icon fonts are trimmed, and
  /// Android lets the app draw behind its bars, as newer versions always do.
  static void prepare() {
    if (_isPrepared) return;
    _isPrepared = true;
    AppIcon.trimFonts();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    LicenseRegistry.addLicense(() async* {
      for (final (font, file) in const [
        ('Inter', 'fonts/Inter-OFL.txt'),
        ('Bricolage Grotesque', 'fonts/BricolageGrotesque-OFL.txt'),
        ('Lucide', 'fonts/Lucide-LICENSE.txt'),
      ]) {
        yield LicenseEntryWithLineBreaks([
          font,
        ], await rootBundle.loadString(file));
      }
    });
  }
}
