import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Surfaces — cool-white
  static const background = Color(0xFFF7F9FC); // cool white
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEEF2F7);

  // Borders — crisp 1px slate
  static const border = Color(0xFFE2E8F0);
  static const borderStrong = Color(0xFFCBD5E1);

  // Primary — royal blue
  static const primary = Color(0xFF2563EB);
  static const primaryHover = Color(0xFF1D4ED8);
  static const primarySoft = Color(0xFFEFF6FF);
  static const onPrimary = Color(0xFFFFFFFF);

  // Accent — crimson (urgent alerts, lost-ID deactivation)
  static const accent = Color(0xFFDC2626);
  static const accentSoft = Color(0xFFFEE2E2);
  static const onAccent = Color(0xFFFFFFFF);

  // Status
  static const success = Color(0xFF15803D); // forest green — locked/closed
  static const successSoft = Color(0xFFDCFCE7);
  static const danger = Color(0xFFB91C1C); // crimson — urgent
  static const dangerSoft = Color(0xFFFEE2E2);
  static const warning = Color(0xFFD97706); // amber — open door
  static const warningSoft = Color(0xFFFEF3C7);

  // Text — slate
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);
  static const textTertiary = Color(0xFF94A3B8);
  static const textInverse = Color(0xFFFFFFFF);

  // Deep navy RFID credential card
  static const cardDark = Color(0xFF0F1D40);
  static const cardDarkAlt = Color(0xFF16295C);

  // Misc
  static const scrim = Color(0x660F172A);
  static const bellDot = Color(0xFFDC2626);
}
