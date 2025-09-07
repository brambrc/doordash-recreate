import 'package:flutter/material.dart';

class AppColors {
  // Primary DoorDash colors
  static const Color primary = Color(0xFFFF3008); // DoorDash red
  static const Color primaryDark = Color(0xFFE02B00);
  static const Color primaryLight = Color(0xFFFF5722);
  
  // Secondary colors
  static const Color secondary = Color(0xFF000000);
  static const Color secondaryLight = Color(0xFF333333);
  
  // Background colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundGrey = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(0xFFF5F5F5);
  
  // Text colors
  static const Color textPrimary = Color(0xFF191919);
  static const Color textSecondary = Color(0xFF767676);
  static const Color textMuted = Color(0xFFB1B1B1);
  static const Color textWhite = Color(0xFFFFFFFF);
  
  // Success and error colors
  static const Color success = Color(0xFF00A651);
  static const Color successLight = Color(0xFFE8F5E8);
  static const Color error = Color(0xFFE74C3C);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFF39C12);
  static const Color warningLight = Color(0xFFFFF3CD);
  
  // Border colors
  static const Color border = Color(0xFFE5E5E5);
  static const Color borderLight = Color(0xFFF0F0F0);
  static const Color divider = Color(0xFFEEEEEE);
  
  // Rating and stars
  static const Color rating = Color(0xFFFFD700);
  static const Color ratingBorder = Color(0xFFFFB300);
  
  // Special colors
  static const Color discount = Color(0xFF00A651);
  static const Color promo = Color(0xFFFF6B35);
  static const Color delivery = Color(0xFF4A90E2);
  
  // Shadow colors
  static const Color shadow = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);
  
  // Status colors
  static const Color online = Color(0xFF00A651);
  static const Color offline = Color(0xFF767676);
  static const Color busy = Color(0xFFFF3008);
  
  // Category colors (for visual variety)
  static const List<Color> categoryColors = [
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF96CEB4),
    Color(0xFFFECA57),
    Color(0xFFFF9FF3),
    Color(0xFF54A0FF),
    Color(0xFF5F27CD),
  ];
  
  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [background, backgroundGrey],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppShadows {
  static const BoxShadow light = BoxShadow(
    color: AppColors.shadowLight,
    offset: Offset(0, 2),
    blurRadius: 4,
    spreadRadius: 0,
  );
  
  static const BoxShadow medium = BoxShadow(
    color: AppColors.shadow,
    offset: Offset(0, 4),
    blurRadius: 8,
    spreadRadius: 0,
  );
  
  static const BoxShadow heavy = BoxShadow(
    color: AppColors.shadow,
    offset: Offset(0, 8),
    blurRadius: 16,
    spreadRadius: 0,
  );
  
  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
    ),
  ];
  
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: AppColors.shadow,
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];
}
