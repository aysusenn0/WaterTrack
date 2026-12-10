import 'package:flutter/material.dart';

/// Uygulamanın renkleri: açık mavi, beyaz, lacivert.
/// Renkleri tek yerde tutarız; değiştirmek istersek sadece burayı düzenleriz.
class AppColors {
  static const Color navy = Color(0xFF0D2C54); // Lacivert: başlıklar, ana butonlar
  static const Color blue = Color(0xFF42A5F5); // Mavi: ilerleme, grafik sütunları
  static const Color lightBlue = Color(0xFFE3F2FD); // Açık mavi: arka plan
  static const Color white = Colors.white; // Beyaz: kartlar
  static const Color grey = Color(0xFF6B7A90); // Gri: açıklama yazıları
  static const Color red = Color(0xFFD32F2F); // Kırmızı: silme butonu, hatalar
}
