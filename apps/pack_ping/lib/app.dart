import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

class PackPingApp extends StatelessWidget {
  const PackPingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PackPing',
      home: const HomeScreen(),
    );
  }
}
