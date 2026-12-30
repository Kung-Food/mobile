import 'package:material_ui/material_ui.dart';

/// The app: one screen showing its name.
class KungFoodApp extends StatelessWidget {
  const KungFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Kung Food',
      home: Scaffold(body: Center(child: Text('Kung Food'))),
    );
  }
}
