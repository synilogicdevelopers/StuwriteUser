import 'package:flutter/material.dart';
import 'package:stuwrite_user/utill/color_resources.dart';

// The light theme's navy is invisible on a dark background (icons, text and highlights all use the primary colour),
// so the dark theme uses a lighter blue of the same hue.
Color _primaryColor = const Color(0xFF5A82DE);
Color _secondaryColor = ColorResources.colorPrimaryVariant;

ThemeData dark = ThemeData(
  fontFamily: 'TitilliumWeb',
  fontFamilyFallback: const ['NotoSansDevanagari'],
  primaryColor: _primaryColor,
  brightness: Brightness.dark,
  highlightColor: const Color(0xFF252525),
  hintColor: const Color(0xFF8E9BB8), // secondary text / icons / old prices (the previous very dark blue was unreadable on the dark page)
  cardColor: const Color(0xFF242424),
  scaffoldBackgroundColor: const Color(0xFF000000),
  splashColor: Colors.transparent,


  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFFE9EEF4)),  // Text color primary
    bodyMedium: TextStyle(color: Color(0xFFE9EEF4)), // Text color Secondary
    bodySmall: TextStyle(color: Color(0xFFE9EEF4)),  // Text color Light grey
    titleMedium: TextStyle(color: Color(0xFFE9EEF4)), // Titles (shop names, totals, struck prices)
  ),

  colorScheme : ColorScheme.dark(
    primary: _primaryColor,  // Primary Color
    secondary: _secondaryColor,  // Secondary Color
    tertiary: const Color(0xFFFFBB38), // Warning Color
    tertiaryContainer: const Color(0xFF6C7A8E),
    surface: const Color(0xFF2D2D2D),
    onPrimary: ColorResources.colorPrimaryLight,
    onTertiaryContainer: const Color(0xFF04BB7B), // Success Color
    primaryContainer: ColorResources.colorPrimaryMedium,
    onSecondaryContainer: const Color(0x912A2A2A),
    outline: const Color(0xff5C8FFC), // Info Color
    onTertiary: const Color(0xFF545252),
    secondaryContainer: const Color(0xFFE9EEF4),
    surfaceContainer: const Color(0xFFFB6C4C),
    error: const Color(0xFFFF4040), // Danger Color
    shadow: const Color(0xFFF4F7FC),
  ),

  pageTransitionsTheme: const PageTransitionsTheme(builders: {
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
  }),
);