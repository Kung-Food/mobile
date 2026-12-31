import 'package:kung_food/ui/app_icon.dart';

/// The tabs of the app, in the web app's order.
enum ShellTab {
  tonight(AppIcon.tonight, 'Tonight'),
  recipes(AppIcon.recipes, 'Recipes'),
  plan(AppIcon.plan, 'Plan'),
  pantry(AppIcon.pantry, 'Pantry'),
  shopping(AppIcon.shopping, 'Shopping');

  const ShellTab(this.icon, this.title);

  final AppIcon icon;
  final String title;
}
