import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF6366F1);      // Indigo 500
  static const Color primaryDark = Color(0xFF4F46E5);  // Indigo 600
  static const Color accent = Color(0xFF8B5CF6);       // Violet 500

  // Semantic
  static const Color success = Color(0xFF10B981);      // Emerald 500
  static const Color warning = Color(0xFFF59E0B);      // Amber 500
  static const Color error = Color(0xFFEF4444);        // Red 500
  static const Color info = Color(0xFF3B82F6);         // Blue 500

  // Light theme
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color onSurfaceLight = Color(0xFF1F2937);
  static const Color subtleLight = Color(0xFF6B7280);
  static const Color borderLight = Color(0xFFE5E7EB);

  // Dark theme
  static const Color backgroundDark = Color(0xFF0F1117);
  static const Color surfaceDark = Color(0xFF1A1D27);
  static const Color onSurfaceDark = Color(0xFFF9FAFB);
  static const Color subtleDark = Color(0xFF9CA3AF);
  static const Color borderDark = Color(0xFF374151);

  // Subscription tiers
  static const Color freePlan = Color(0xFF6B7280);
  static const Color proPlan = Color(0xFF6366F1);
  static const Color enterprisePlan = Color(0xFFF59E0B);
}
