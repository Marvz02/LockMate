import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Surfaces — cool-gray / crisp white
  static const background = Color(0xFFF3F6FB); // light cool gray
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEDF1F8);

  // Borders — crisp 1px slate
  static const border = Color(0xFFE2E8F0);
  static const borderStrong = Color(0xFFCBD5E1);

  // Deep institutional navy — primary containers & hero surfaces
  static const navy = Color(0xFF0B1E3D);
  static const navyDeep = Color(0xFF061224);
  static const navyLight = Color(0xFF133364);

  // Electric blue — vibrant primary accents
  static const primary = Color(0xFF1E7BFF);
  static const primaryHover = Color(0xFF0A63E0);
  static const primarySoft = Color(0xFFE7F1FF);
  static const onPrimary = Color(0xFFFFFFFF);

  // Gradients — hero headers & virtual cards
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDeep, navy, navyLight],
    stops: [0.0, 0.55, 1.0],
  );
  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDeep, navyLight, Color(0xFF1B54C4)],
    stops: [0.0, 0.6, 1.0],
  );
  static const electricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryHover],
  );

  // Accent — red urgent alerts & lost-ID deactivation
  static const accent = Color(0xFFDC2626);
  static const accentSoft = Color(0xFFFEE2E2);
  static const onAccent = Color(0xFFFFFFFF);

  // Status — emerald (Available), sky (Occupied), amber (Door Ajar), red (Error/Alert)
  static const success = Color(0xFF059669); // emerald
  static const successSoft = Color(0xFFD1FAE5);
  static const sky = Color(0xFF0EA5E9); // occupied / electric sky
  static const skySoft = Color(0xFFE0F2FE);
  static const danger = Color(0xFFDC2626); // error / alert
  static const dangerSoft = Color(0xFFFEE2E2);
  static const warning = Color(0xFFF59E0B); // door ajar / warning
  static const warningSoft = Color(0xFFFEF3C7);

  // Text — navy-tinted slate
  static const textPrimary = Color(0xFF0F1B33);
  static const textSecondary = Color(0xFF475569);
  static const textTertiary = Color(0xFF94A3B8);
  static const textInverse = Color(0xFFFFFFFF);

  // Deep navy credential surfaces (legacy aliases)
  static const cardDark = navy;
  static const cardDarkAlt = navyLight;

  // Misc
  static const scrim = Color(0x660F1B33);
  static const bellDot = Color(0xFFDC2626);
  static const glassFill = Color(0xCCFFFFFF); // translucent glass header fill
  static const glassBorder = Color(0x33FFFFFF);
}
