import 'package:flutter/material.dart';

class AppConstants {
  // Warna konsisten untuk tema warung - PAKAI WARNA DARK THEME
  static const Color primaryColor = Color(0xFF2E7D32); // Hijau
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color backgroundColor = Color(0xFF121212); // Dark background
  static const Color cardColor = Color(0xFF1E1E1E);
  static const Color textColor = Colors.white;
  static const Color textSecondaryColor = Color(0xFFB0B0B0);

  // Gradient untuk background (Dark Theme)
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0F0D), Color(0xFF1A2520), Color(0xFF2E7D32)],
  );

  // App info
  static const String appName = 'WarungKu';
  static const String appVersion = '1.0.0';

  // Kategori produk default
  static List<String> productCategories = [
    'Makanan',
    'Minuman',
    'Snack',
    'Sembako',
    'ATK',
    'Lainnya',
  ];

  // Login credentials
  static const Map<String, String> userCredentials = {
    'ari': 'ari123', // Full access
    'pembeli': 'pembeli123', // Hanya lihat & pesan
  };

  // Phone Configuration
  static const String adminPhoneNumber =
      '6282313851051'; // GANTI DENGAN NOMOR ADMIN

  // Text Styles untuk konsistensi
  static TextStyle titleStyle = const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    fontFamily: 'Poppins',
  );

  static TextStyle subtitleStyle = const TextStyle(
    fontSize: 16,
    color: textSecondaryColor,
    fontFamily: 'Poppins',
  );

  static TextStyle cardTitleStyle = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFamily: 'Poppins',
  );

  static TextStyle cardSubtitleStyle = const TextStyle(
    fontSize: 14,
    color: textSecondaryColor,
    fontFamily: 'Poppins',
  );

  static TextStyle buttonTextStyle = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFamily: 'Poppins',
  );

  // AppBar Style
  static AppBarTheme appBarTheme = const AppBarTheme(
    backgroundColor: Color(0xFF1E1E1E),
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: 'Poppins',
    ),
    iconTheme: IconThemeData(color: Colors.white),
  );

  // Card Style
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // Input Decoration
  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textSecondaryColor),
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[700]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
