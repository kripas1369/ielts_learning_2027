import 'package:flutter/material.dart';

/// Type roles for IELTS Learning 2027. Screens ask for a role, never a size.
///
/// Inter for Latin (EN/DE); Noto Sans Devanagari falls back for Nepali glyphs.
abstract final class AppTypography {
  static const String latinFamily = 'Inter';
  static const String nepaliFamily = 'NotoSansDevanagari';

  static TextTheme build(Color primary, Color secondary) {
    TextStyle s(
      double size,
      double height,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: latinFamily,
        fontFamilyFallback: const [nepaliFamily],
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: tracking,
        color: color ?? primary,
      );
    }

    return TextTheme(
      displaySmall: s(44, 48, FontWeight.w700, tracking: -1),
      headlineMedium: s(28, 34, FontWeight.w700, tracking: -0.4),
      headlineSmall: s(21, 30, FontWeight.w500, tracking: -0.1),
      titleLarge: s(22, 28, FontWeight.w600, tracking: -0.2),
      titleMedium: s(20, 26, FontWeight.w600, tracking: -0.1),
      bodyLarge: s(17, 25, FontWeight.w400),
      bodyMedium: s(15, 22, FontWeight.w400, color: secondary),
      bodySmall: s(13, 18, FontWeight.w400, color: secondary),
      labelLarge: s(15, 20, FontWeight.w600),
      labelMedium: s(13, 16, FontWeight.w600, color: secondary),
      labelSmall: s(11, 14, FontWeight.w600, color: secondary),
    );
  }
}

/// Named access to the roles: `context.text.question`.
@immutable
class AppText {
  const AppText(this._theme);

  final TextTheme _theme;

  TextStyle get display => _theme.displaySmall!;
  TextStyle get titleXL => _theme.headlineMedium!;
  TextStyle get title => _theme.titleLarge!;
  TextStyle get headline => _theme.titleMedium!;
  TextStyle get question => _theme.headlineSmall!;
  TextStyle get body => _theme.bodyLarge!;
  TextStyle get bodyStrong =>
      _theme.bodyLarge!.copyWith(fontWeight: FontWeight.w600);
  TextStyle get bodySmall => _theme.bodyMedium!;
  TextStyle get label => _theme.labelLarge!;
  TextStyle get labelSmall => _theme.labelSmall!;
  TextStyle get caption => _theme.bodySmall!;

  TextStyle get number => _theme.displaySmall!.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get numberSmall => _theme.titleLarge!.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

extension AppTextX on BuildContext {
  AppText get text => AppText(Theme.of(this).textTheme);
}
