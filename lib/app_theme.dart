import 'package:flutter/material.dart';

// Change the shared colors and text styles here.
const mint = Color(0xff64f5d2),
    ink = Color(0xff090e1c),
    panel = Color(0xff171e31);
const purple = Color(0xffbaa6ff);
const gap = SizedBox(height: 16);
const heading = TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 22,
  letterSpacing: -0.6,
);
const amountStyle = TextStyle(
  color: mint,
  fontWeight: FontWeight.bold,
  fontSize: 16,
);

ThemeData gameTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: ink,
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
      ).copyWith(
        primary: mint,
        onPrimary: ink,
        surface: panel,
        secondaryContainer: const Color(0xff343058),
      ),
  navigationBarTheme: const NavigationBarThemeData(backgroundColor: panel),
  appBarTheme: const AppBarThemeData(
    backgroundColor: ink,
    centerTitle: false,
    scrolledUnderElevation: 0,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: panel,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 50),
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    ),
  ),
);
