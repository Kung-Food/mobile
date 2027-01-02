import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The icons the app draws, under our own names.
enum AppIcon {
  tonight(LucideIcons.flame),
  recipes(LucideIcons.bookOpen),
  plan(LucideIcons.calendarDays),
  pantry(LucideIcons.refrigerator),
  shopping(LucideIcons.listChecks),
  close(LucideIcons.x),
  back(LucideIcons.chevronLeft),
  open(LucideIcons.chevronRight),
  warning(LucideIcons.triangleAlert),
  add(LucideIcons.plus),
  remove(LucideIcons.minus),
  more(LucideIcons.ellipsis),
  expand(LucideIcons.chevronDown),
  chosen(LucideIcons.check),
  search(LucideIcons.search),
  sort(LucideIcons.arrowUpDown),
  filters(LucideIcons.slidersHorizontal),
  liked(LucideIcons.thumbsUp),
  tolerated(LucideIcons.meh),
  refused(LucideIcons.thumbsDown);

  const AppIcon(this.data);

  final IconData data;

  /// Lets a release build leave out the glyphs of every font of the icon
  /// package that the app does not draw; the package asks for this call.
  static void trimFonts() => LucideIcons.forceCompileTimeTreeShaking();
}
