import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/constant/app_sizes.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Color(0xffE51B25), primary: Color(0xffE51B25), tertiary: Color(0xFFF3F9FB)),
    useMaterial3: true,
    fontFamily: 'SpaceGrotesk',
    scaffoldBackgroundColor: Colors.grey.shade50,
    cardColor: Colors.white,
    cardTheme: CardThemeData(color: Colors.white, elevation: 0),
    filledButtonTheme: filledButtonStyle,
    outlinedButtonTheme: outlinedButtonStyle,
    elevatedButtonTheme: elevatedButtonStyle,
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xfff9f9f9),
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 18, fontFamily: 'SpaceGrotesk'),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
  // static ThemeData darkTheme = ThemeData();

  static ElevatedButtonThemeData elevatedButtonStyle = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radius))),
  );

  static FilledButtonThemeData filledButtonStyle = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radius)),

      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'SpaceGrotesk', fontSize: 15, letterSpacing: 0.3),

      elevation: 0,
      shadowColor: Colors.transparent,
    ),
  );

  static OutlinedButtonThemeData outlinedButtonStyle = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: BorderSide(color: Colors.grey, width: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radius)),
    ),
  );
}
