import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Ooredoo Brand Colors - Real Red (like the logo)
  static const Color primary = Color(0xFFE60000); // Ooredoo Red
  static const Color primaryDark = Color(0xFFCC0000);
  static const Color primaryLight = Color(0xFFFF4D4D);

  static const Color secondary = Color(0xFF1F1F1F); // Dark Gray
  static const Color secondaryLight = Color(0xFF404040);

  static const Color accent = Color(0xFFF5F5F5); // Light Gray
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF9F9F9);

  static const Color textPrimary = Color(0xFF1F1F1F);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  static const Color textLight = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  static const Color border = Color(0xFFEEEEEE);
  static const Color borderDark = Color(0xFFDDDDDD);

  static LinearGradient get primaryGradient => LinearGradient(
    colors: [primary, Color(0xFFCC0000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'EN_ATTENTE': return warning;
      case 'EN_VALIDATION': return info;
      case 'VALIDE': return success;
      case 'PROVISIONNEE': return success;
      case 'COMPLETEE': return success;
      case 'REFUSEE': return error;
      case 'RUNNING': return success;
      case 'STOPPED': return textTertiary;
      default: return textSecondary;
    }
  }

  static Color getStatusBackgroundColor(String status) {
    final color = getStatusColor(status);
    return color.withOpacity(0.1);
  }
}