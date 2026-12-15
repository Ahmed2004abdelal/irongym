import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF0F1115);
  static const surface = Color(0xFF1A1D24);
  static const border = Color(0xFF2A2F3A);
  static const accent = Color(0xFFC6FF00);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const text = Color(0xFFF5F7FA);
  static const muted = Color(0xFF9AA3B2);
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.accent,
        onPrimary: AppColors.background,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.muted,
        outline: AppColors.border,
        error: AppColors.danger,
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
  );
}

/// الشكل الموحد للكروت
BoxDecoration panelDecoration({Color border = AppColors.border}) =>
    BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(12),
    );
