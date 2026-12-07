
import 'package:flutter/material.dart';

class AppTheme {
  // WARNA UTAMA THE DEWIS
  static const Color cokelat = Color(0xFF592301);
  static const Color cokelatTerang = Color(0xFF82431D);
  static const Color peach = Color(0xFFFFD6B4);
  static const Color peachMuda = Color(0xFFFFE8D8);
  static const Color putih = Colors.white;
  static const Color garis = Color(0xFFE5C3A8);
  static const Color teks = Color(0xFF2B211B);
  static const Color teksSekunder = Color(0xFF87624B);

  // TEMA UTAMA
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: peach,

      colorScheme: ColorScheme.fromSeed(
        seedColor: cokelat,
        primary: cokelat,
        secondary: peach,
        surface: putih,
      ),

      // APP BAR
      appBarTheme: const AppBarTheme(
        backgroundColor: peach,
        foregroundColor: cokelat,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: cokelat,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),

      // TOMBOL
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cokelat,
          foregroundColor: putih,
          elevation: 0,
          minimumSize: const Size(100, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // INPUT TEXT
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: putih,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 13,
        ),
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: garis),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: garis),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: cokelat,
            width: 1.5,
          ),
        ),
      ),

      // KARTU
      cardTheme: CardThemeData(
        color: putih,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: garis),
        ),
      ),

      // DIVIDER
      dividerTheme: const DividerThemeData(
        color: garis,
        thickness: 1,
      ),

      // DRAWER
      drawerTheme: const DrawerThemeData(
        backgroundColor: cokelat,
        elevation: 0,
      ),

      // SNACKBAR
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cokelat,
        contentTextStyle: const TextStyle(
          color: putih,
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
