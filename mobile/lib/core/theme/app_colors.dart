import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Surfaces
  static const background = Color(0xFFFAF9F6); // warm alabaster
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF3F2EE);

  // Borders — crisp 1px neutral
  static const border = Color(0xFFE4E2DC);
  static const borderStrong = Color(0xFFCFCCC4);

  // Primary — deep charcoal-indigo
  static const primary = Color(0xFF2C2E4A);
  static const primaryHover = Color(0xFF3A3D5F);
  static const onPrimary = Color(0xFFFFFFFF);

  // Accent — rust-amber (alerts)
  static const accent = Color(0xFFC2652D);
  static const accentSoft = Color(0xFFFDF1E7);
  static const onAccent = Color(0xFFFFFFFF);

  // Status
  static const success = Color(0xFF2E7D4F);
  static const successSoft = Color(0xFFE8F4ED);
  static const danger = Color(0xFFB33A3A);
  static const dangerSoft = Color(0xFFF9E9E9);
  static const warning = Color(0xFFC2652D);
  static const warningSoft = Color(0xFFFDF1E7);

  // Text
  static const textPrimary = Color(0xFF1C1D26);
  static const textSecondary = Color(0xFF5C5E6B);
  static const textTertiary = Color(0xFF8A8C98);
  static const textInverse = Color(0xFFFFFFFF);

  // Dark RFID card
  static const cardDark = Color(0xFF2C2E4A);
  static const cardDarkAlt = Color(0xFF232540);

  // Misc
  static const scrim = Color(0x661C1D26);
  static const bellDot = Color(0xFFC2652D);
}
