import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

// Define your theme data
ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColors.accent,
  useMaterial3: false,
  scaffoldBackgroundColor: AppColors.white,
  appBarTheme: const AppBarTheme(
    elevation: 0,
    backgroundColor: AppColors.white,
    foregroundColor: AppColors.black,
  ),
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: AppColors.black[500],
    selectionColor: AppColors.black[500],
    selectionHandleColor: AppColors.black[500],
  ),
  inputDecorationTheme: const InputDecorationTheme(
    isDense: true,
    border: InputBorder.none,
    hintStyle: TextStyle(color: Colors.black45),
    contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 0),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 70,
    labelTextStyle: MaterialStatePropertyAll(
      GoogleFonts.inter().copyWith(
        height: 1,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.cabin(
      fontSize: 28,
      color: AppColors.black,
      fontWeight: FontWeight.w800,
    ),
    displayMedium: GoogleFonts.cabin().copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    displaySmall: GoogleFonts.cabin().copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800),
    titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
    labelLarge: GoogleFonts.inter().copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
    ),
    labelMedium: GoogleFonts.inter().copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    labelSmall: GoogleFonts.inter().copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w400,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
    ),
    headlineMedium: GoogleFonts.inter(
      fontWeight: FontWeight.w800,
    ).copyWith(fontSize: 18),
    headlineSmall: GoogleFonts.inter(
      fontWeight: FontWeight.w800,
    ).copyWith(fontSize: 12),
    bodyLarge: GoogleFonts.roboto(
      fontWeight: FontWeight.w800,
      color: AppColors.black,
    ).copyWith(fontSize: 18),
    bodyMedium: GoogleFonts.roboto(color: AppColors.black, fontWeight: FontWeight.w600, fontSize: 14),
    bodySmall: GoogleFonts.roboto(
      color: AppColors.black,
    ).copyWith(fontSize: 12),
  ),
);
