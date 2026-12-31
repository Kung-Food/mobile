import 'package:kung_food/app/app_shell.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_toasts_host.dart';
import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The app: Kung Food's look, light or dark as the phone is, around the tabs.
class KungFoodApp extends StatefulWidget {
  const KungFoodApp({super.key});

  @override
  State<KungFoodApp> createState() => _KungFoodAppState();
}

class _KungFoodAppState extends State<KungFoodApp> {
  @override
  void initState() {
    super.initState();
    AppLook.prepare();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kung Food',
    debugShowCheckedModeBanner: false,
    theme: AppLook.buildTheme(AppColors.light, Brightness.light),
    darkTheme: AppLook.buildTheme(AppColors.dark, Brightness.dark),
    // Above the navigator, so that a message is over a sheet.
    builder: (context, child) => AppToastsHost(child: child!),
    home: const AppShell(),
  );
}
