import 'dart:io';
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF5B21B6);
  static const primarySoft = Color(0xFFF1EAFF);
  static const secondary = Color(0xFFF97316);
  static const secondarySoft = Color(0xFFFFEBDD);
  static const background = Color(0xFFF8F7FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF1F0F7);
  static const text = Color(0xFF211A2E);
  static const muted = Color(0xFF746D80);
  static const border = Color(0xFFE9E5EF);
  static const success = Color(0xFF15966A);
  static const warning = Color(0xFFE58A17);
  static const danger = Color(0xFFE34850);
}

abstract final class AppSpacing {
  static const double page = 20;
  static const double section = 28;
  static const double card = 18;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
    error: AppColors.danger,
  );
  const radius = BorderRadius.all(Radius.circular(18));
  const border = BorderSide(color: AppColors.border);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Roboto',
    splashFactory: InkSparkle.splashFactory,
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        height: 1.12,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
        letterSpacing: -.8,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        height: 1.18,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
        letterSpacing: -.5,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
        letterSpacing: -.25,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.text),
      bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: AppColors.text),
      bodySmall: TextStyle(fontSize: 12, height: 1.4, color: AppColors.muted),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: .1,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleSpacing: AppSpacing.page,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
        letterSpacing: -.2,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius, side: border),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: OutlineInputBorder(borderRadius: radius, borderSide: border),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: border,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.primary, width: 1.7),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.danger),
      ),
      labelStyle: TextStyle(color: AppColors.muted),
      hintStyle: TextStyle(color: AppColors.muted),
      prefixIconColor: AppColors.muted,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(48, 54),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        disabledForegroundColor: AppColors.muted,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 54),
        foregroundColor: AppColors.text,
        side: border,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primarySoft,
      side: border,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: const TextStyle(fontSize: 13, color: AppColors.text),
      secondaryLabelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryDark,
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      contentTextStyle: TextStyle(color: Colors.white),
      insetPadding: EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primarySoft,
      elevation: 0,
    ),
  );
}

abstract final class AppSnackBar {
  static void showSuccess(BuildContext context, String message) {
    _show(
      context,
      message,
      backgroundColor: const Color(0xFFE8F8F2),
      textColor: const Color(0xFF0F5B3F),
      iconColor: AppColors.success,
      borderColor: const Color(0xFFC7EBDD),
      icon: Icons.check_circle_rounded,
    );
  }

  static void showError(BuildContext context, String message) {
    _show(
      context,
      message,
      backgroundColor: const Color(0xFFFDF2F2),
      textColor: const Color(0xFF8C1D24),
      iconColor: AppColors.danger,
      borderColor: const Color(0xFFFAD2D4),
      icon: Icons.error_rounded,
    );
  }

  static void showWarning(BuildContext context, String message) {
    _show(
      context,
      message,
      backgroundColor: const Color(0xFFFEF8EB),
      textColor: const Color(0xFF8A4E00),
      iconColor: AppColors.warning,
      borderColor: const Color(0xFFFBE7C6),
      icon: Icons.warning_rounded,
    );
  }

  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message,
      backgroundColor: AppColors.primarySoft,
      textColor: AppColors.primaryDark,
      iconColor: AppColors.primary,
      borderColor: const Color(0xFFE5D5FF),
      icon: Icons.info_rounded,
    );
  }

  static void _show(
    BuildContext context,
    String message, {
    required Color backgroundColor,
    required Color textColor,
    required Color iconColor,
    required Color borderColor,
    required IconData icon,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.only(
          bottom: 24,
          left: 16,
          right: 16,
        ),
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AvatarPreset {
  final String key;
  final IconData icon;
  final Color color;

  const AvatarPreset({
    required this.key,
    required this.icon,
    required this.color,
  });
}

const List<AvatarPreset> avatarPresets = [
  AvatarPreset(key: 'face_teal', icon: Icons.face_rounded, color: Color(0xFF00BFA5)),
  AvatarPreset(key: 'face_pink', icon: Icons.face_3_rounded, color: Colors.pink),
  AvatarPreset(key: 'face_blue', icon: Icons.face_6_rounded, color: Colors.blue),
  AvatarPreset(key: 'emoji_amber', icon: Icons.emoji_emotions_rounded, color: Colors.amber),
  AvatarPreset(key: 'pets_brown', icon: Icons.pets_rounded, color: Colors.brown),
  AvatarPreset(key: 'game_red', icon: Icons.sports_esports_rounded, color: Colors.red),
  AvatarPreset(key: 'star_orange', icon: Icons.star_rounded, color: Colors.orange),
  AvatarPreset(key: 'sparkles_purple', icon: Icons.auto_awesome_rounded, color: Colors.purple),
];

abstract final class AvatarHelper {
  static AvatarPreset? getPreset(String? key) {
    if (key == null) return null;
    for (final p in avatarPresets) {
      if (p.key == key) return p;
    }
    return null;
  }

  static Widget buildAvatar(
    String? avatarKey,
    String fullName, {
    double radius = 30,
    double fontSize = 24,
    Color? fallbackBgColor,
    Color? fallbackTextColor,
  }) {
    if (avatarKey != null) {
      final preset = getPreset(avatarKey);
      if (preset != null) {
        return CircleAvatar(
          radius: radius,
          backgroundColor: preset.color.withValues(alpha: 0.15),
          child: Icon(
            preset.icon,
            size: radius * 1.1,
            color: preset.color,
          ),
        );
      } else {
        try {
          final file = File(avatarKey);
          if (file.existsSync()) {
            return CircleAvatar(
              radius: radius,
              backgroundImage: FileImage(file),
              backgroundColor: Colors.transparent,
            );
          }
        } catch (_) {}
      }
    }
    // Fallback to name initials
    final initial = fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: fallbackBgColor ?? const Color(0xFF00BFA5).withValues(alpha: 0.15),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: fallbackTextColor ?? const Color(0xFF00BFA5),
        ),
      ),
    );
  }
}
