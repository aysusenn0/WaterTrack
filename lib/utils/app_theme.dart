import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Uygulamanın genel görünümü (Android'deki themes.xml gibi).
/// Butonlar, kartlar ve giriş alanları burada bir kez ayarlanır;
/// tüm ekranlar bu ayarları otomatik kullanır.
class AppTheme {
  // Yuvarlak köşe yarıçapı (butonlar, kartlar, giriş alanları)
  static final BorderRadius _rounded = BorderRadius.circular(16);

  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.blue,
        surface: AppColors.white,
      ),

      // Sayfa arka planı: açık mavi
      scaffoldBackgroundColor: AppColors.lightBlue,

      // Üst başlık çubuğu: lacivert zemin, beyaz yazı
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        centerTitle: true,
        elevation: 0,
      ),

      // Kartlar: beyaz, yuvarlak köşeli
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: _rounded),
      ),

      // Dolu butonlar: lacivert zemin, beyaz yazı, yuvarlak köşeli
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(borderRadius: _rounded),
        ),
      ),

      // Çerçeveli butonlar ("Son kaydı sil"): yuvarlak köşeli
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(borderRadius: _rounded),
        ),
      ),

      // Yazı giriş alanları: beyaz zemin, yuvarlak çerçeve
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(borderRadius: _rounded),
        focusedBorder: OutlineInputBorder(
          borderRadius: _rounded,
          borderSide: const BorderSide(color: AppColors.navy, width: 2),
        ),
      ),

      // Alt bilgi mesajları (SnackBar): lacivert, yuvarlak köşeli
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
