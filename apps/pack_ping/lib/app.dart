import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

class PackPingApp extends StatelessWidget {
  const PackPingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'Pretendard',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6100FF),
          primary: const Color(0xFF6100FF),
          secondary: const Color(0xFF39C3B6),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(80, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(80, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      title: 'PackPing',
      home: const HomeScreen(),
    );
  }
}
