import 'package:flutter/material.dart';

/// Paleta de colores de la app. Minimalista, con un acento inspirado
/// en la identidad Pepsi pero sin usar la marca directamente (azul).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0B4CA8); // azul Pepsi
  static const Color primaryDark = Color(0xFF063375);
  static const Color accent = Color(0xFFE21A23); // rojo Pepsi (detalles)

  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF1A1D23);
  static const Color textSecondary = Color(0xFF6B7280);

  static const Color success = Color(0xFF16A34A);
  static const Color danger = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);

  static const Color border = Color(0xFFE5E7EB);
}
