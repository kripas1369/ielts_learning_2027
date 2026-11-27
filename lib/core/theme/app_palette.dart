import 'package:flutter/widgets.dart';

/// Raw palette for IELTS Learning 2027 — cool paper, academic indigo, band gold, teal.
///
/// Widgets must never read these directly. They exist so [AppTheme] can build
/// token sets without screens hard-coding hex values.
abstract final class AppPalette {
  // Light
  static const Color lightCanvas = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF0EEE8);
  static const Color lightSeparator = Color(0xFFE8E6E1);
  static const Color lightTextPrimary = Color(0xFF17191C);
  static const Color lightTextSecondary = Color(0xFF777777);
  static const Color lightTextTertiary = Color(0xFF9A9A9A);

  static const Color lightPrimary = Color(0xFF0F75BC);
  static const Color lightPrimaryLight = Color(0xFF25AAE1);
  static const Color lightPrimaryPressed = Color(0xFF0C5F99);
  static const Color lightPrimarySoft = Color(0xFFE6F6FC);

  static const Color lightSuccess = Color(0xFF39845A);
  static const Color lightSuccessSoft = Color(0xFFE4F0EA);
  static const Color lightError = Color(0xFFDC2626);
  static const Color lightErrorSoft = Color(0xFFFDECEC);
  static const Color lightWarning = Color(0xFF8A6A18);
  static const Color lightWarningSoft = Color(0xFFF7EFDC);

  /// Gold accent for progress, achievements, badges.
  static const Color lightAccentGold = Color(0xFFD97706);

  // Dark
  static const Color darkCanvas = Color(0xFF12141A);
  static const Color darkSurface = Color(0xFF1C1F26);
  static const Color darkSurfaceAlt = Color(0xFF242830);
  static const Color darkSeparator = Color(0xFF2A2E36);
  static const Color darkTextPrimary = Color(0xFFF2F5F8);
  static const Color darkTextSecondary = Color(0xFFA0A4AB);
  static const Color darkTextTertiary = Color(0xFF7A808A);

  static const Color darkPrimary = Color(0xFF25AAE1);
  static const Color darkPrimaryPressed = Color(0xFF0F75BC);
  static const Color darkPrimarySoft = Color(0xFF0D2B3E);

  static const Color darkSuccess = Color(0xFF57C08F);
  static const Color darkSuccessSoft = Color(0xFF122C22);
  static const Color darkError = Color(0xFFE85A62);
  static const Color darkErrorSoft = Color(0xFF3A1A1D);
  static const Color darkWarning = Color(0xFFD8B45F);
  static const Color darkWarningSoft = Color(0xFF2C2417);

  static const Color darkAccentGold = Color(0xFFFBBF24);

  static const Color onLightPrimary = Color(0xFFFFFFFF);
  static const Color onDarkPrimary = Color(0xFFFFFFFF);

  /// Brand accent (app icon / logo background).
  static const Color brandRed = Color(0xFF0F75BC);
}
