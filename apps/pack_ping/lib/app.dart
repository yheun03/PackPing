import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

class PackPingApp extends StatelessWidget {
  const PackPingApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PackPing',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Pretendard',
      colorScheme: ColorScheme.fromSeed(
        seedColor: PackColors.purple,
        primary: PackColors.purple,
        secondary: const Color(0xFF39C3B6),
        surface: PackColors.paper,
        onSurface: PackColors.ink,
      ),
      scaffoldBackgroundColor: PackColors.paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: PackColors.paper,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: PackColors.ink,
          letterSpacing: -1,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(80, 52),
          backgroundColor: PackColors.purple,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(80, 48),
          foregroundColor: PackColors.ink,
          side: const BorderSide(color: Color(0xFFDADDD5), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFDADDD5), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFDADDD5), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: PackColors.purple, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: PackColors.yellow,
        side: const BorderSide(color: Color(0xFFDADDD5), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        labelStyle: const TextStyle(
          fontFamily: 'Pretendard',
          color: PackColors.ink,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: PackColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
    home: const HomeScreen(),
  );
}
