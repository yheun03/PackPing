import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

class PackPingApp extends StatelessWidget {
  const PackPingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'PackPing',
      home: HomeScreen(),
    );
  }
}
