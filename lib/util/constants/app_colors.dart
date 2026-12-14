import 'package:flutter/material.dart';

/// Petly palette, named after the Figma variables (Brand, Grey Shades...).
class AppColors {
  // Brand
  static const Color primary = Color(0xFF06A4C0); // Brand/Primary
  static const Color secondary = Color(0xFF212330); // Brand/Secondary
  static const Color white = Color(0xFFFFFFFF); // Brand/White
  static const Color black = Color(0xFF2A2A2A); // System/Black

  // Backgrounds & borders
  static const Color background = Color(0xFFEDF1F3); // Stroke
  static const Color fieldBorder = Color(0xFFE9EDF4); // Light Shades/Light 900
  static const Color buttonBorder = Color(0xFFEFF0F6);

  // Grey shades
  static const Color grey900 = Color(0xFF202C4B); // Field labels
  static const Color grey700 = Color(0xFF515B73); // Hints & icons
  static const Color grey500 = Color(0xFF838A9B); // Subtitles
  static const Color grey300 = Color(0xFFB5B9C3); // Inactive dots
  static const Color grey200 = Color(0xFFCDD0D7); // Dividers
  static const Color statValue = Color(0xFF9CA1AF); // Pet stats, placeholders

  // Tints
  static const Color primaryTint = Color(0xFFF1FAFB); // Selected chips/cards
  static const Color iconCircle = Color(0xFFE2F5F7); // Round icon backgrounds
  static const Color star = Color(0xFFF8B92B);
  static const Color open = Color(0xFF41B18C);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color danger = Color(0xFFDC2626); // Cancel booking
  static const Color dangerSoft = Color(0xFFE03E3E); // Cancel button
  static const Color logout = Color(0xFFE04F4F);

  // Disable instantiation
  AppColors._();
}
