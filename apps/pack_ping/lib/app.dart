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
      fontFamily: packFontFamily,
      fontFamilyFallback: packFontFallback,
      colorScheme: ColorScheme.fromSeed(
        seedColor: PackColors.purple,
        primary: PackColors.purple,
        secondary: const Color(0xFF39C3B6),
        onSecondary: PackColors.ink,
        surface: PackColors.paper,
        onSurface: PackColors.ink,
        onSurfaceVariant: PackColors.muted,
      ),
      disabledColor: PackColors.muted,
      scaffoldBackgroundColor: PackColors.paper,
      dialogTheme: DialogThemeData(
        backgroundColor: PackColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: PackColors.line),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: packFontFamily,
          fontFamilyFallback: packFontFallback,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: PackColors.ink,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: packFontFamily,
          fontFamilyFallback: packFontFallback,
          fontSize: 15,
          height: 1.5,
          color: PackColors.muted,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          visualDensity: VisualDensity.standard,
          backgroundColor: PackColors.paper,
          foregroundColor: PackColors.muted,
          selectedBackgroundColor: PackColors.yellow,
          selectedForegroundColor: PackColors.ink,
          side: const BorderSide(color: PackColors.line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: const TextStyle(
            fontFamily: packFontFamily,
            fontFamilyFallback: packFontFallback,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PackColors.paper,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: packFontFamily,
          fontFamilyFallback: packFontFallback,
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
          disabledForegroundColor: PackColors.ink,
          disabledBackgroundColor: PackColors.line,
          textStyle: const TextStyle(
            fontFamily: packFontFamily,
            fontFamilyFallback: packFontFallback,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(80, 48),
          foregroundColor: PackColors.ink,
          disabledForegroundColor: PackColors.muted,
          side: const BorderSide(color: PackColors.line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(color: PackColors.muted),
        labelStyle: const TextStyle(color: PackColors.muted),
        helperStyle: const TextStyle(color: PackColors.muted),
        filled: false,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: PackColors.muted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: PackColors.muted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: PackColors.purple, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PackColors.paper,
        selectedColor: PackColors.yellow,
        side: const BorderSide(color: PackColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        labelStyle: const TextStyle(
          fontFamily: packFontFamily,
          fontFamilyFallback: packFontFallback,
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
