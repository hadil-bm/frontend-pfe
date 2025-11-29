import 'package:flutter/material.dart';

class RoleTheme {
  final Color primary;
  final Color secondary;
  final Color accent;
  final LinearGradient gradient;

  RoleTheme({
    required this.primary,
    required this.secondary,
    required this.accent,
  }) : gradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class RoleThemes {
  static final demandeur = RoleTheme(
    primary: const Color(0xFFE60000), // Ooredoo Red
    secondary: const Color(0xFFFF4D4D),
    accent: const Color(0xFFFFE5E5),
  );

  static final cloudTeam = RoleTheme(
    primary: const Color(0xFF0066CC), // Blue
    secondary: const Color(0xFF3399FF),
    accent: const Color(0xFFE5F2FF),
  );

  static final support = RoleTheme(
    primary: const Color(0xFF00A86B), // Green
    secondary: const Color(0xFF00D68F),
    accent: const Color(0xFFE5FFF5),
  );

  static final admin = RoleTheme(
    primary: const Color(0xFF7B2CBF), // Purple
    secondary: const Color(0xFF9D4EDD),
    accent: const Color(0xFFF3E5FF),
  );

  static RoleTheme getThemeForRole(String role) {
    switch (role.toUpperCase()) {
      case 'ROLE_DEMANDEUR':
        return demandeur;
      case 'ROLE_EQUIPECLOUD':
        return cloudTeam;
      case 'ROLE_EQUIPESUPPORT':
        return support;
      case 'ROLE_ADMIN':
        return admin;
      default:
        return demandeur;
    }
  }
}