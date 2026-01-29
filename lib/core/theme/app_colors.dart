import 'package:flutter/material.dart';

/// App color palette - Web3 Minimalist Design
/// Calm, harmonious Slate-based colors
class AppColors {
  AppColors._();

  // ==================== BRAND COLORS ====================
  /// Viki Blue - Primary accent (Vibrant, Trustworthy)
  static const Color primary = Color(0xFF195DE6);

  /// Cabaret - Secondary accent (Energetic)
  static const Color accent = Color(0xFFD24663);

  // ==================== BACKGROUND COLORS ====================
  /// True Black - Main background (Cinematic)
  static const Color background = Color(0xFF111621);

  /// Dark Surface - Cards, Bottom Nav (Material Dark)
  /// Using Slate-800 from design
  static const Color surface = Color(0xFF1E293B);

  /// Elevated Surface - Dialogs, Floating elements
  static const Color surfaceElevated = Color(0xFF1E1E1E);

  // ==================== TEXT COLORS ====================
  /// High Emphasis - White (Titles, Primary Content)
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// Medium Emphasis - Light Grey (Body, Subtitles)
  /// Slate-400
  static const Color textSecondary = Color(0xFF94A3B8);

  /// Low Emphasis - Daker Grey (Hints, Disabled)
  /// Slate-500
  static const Color textMuted = Color(0xFF64748B);

  /// Text on Brand Color
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ==================== SEMANTIC COLORS ====================
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF29B6F6);

  // ==================== BORDER & DIVIDER ====================
  /// Subtle Border
  static const Color border = Color(0xFF333333);

  /// Gentle Divider
  static const Color divider = Color(0xFF262626);

  // ==================== OVERLAYS ====================
  /// Black overlay for media
  static const Color overlay = Color(0x99000000);

  // ==================== GRADIENT HELPERS ====================
  /// Brand Gradient
  static const List<Color> brandGradient = [
    Color(0xFF195DE6),
    Color(0xFF0077CC),
  ];
}
