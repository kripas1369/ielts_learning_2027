import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Semantic colours that Material's [ColorScheme] does not model.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.separator,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primary,
    required this.primaryPressed,
    required this.primarySoft,
    required this.onPrimary,
    required this.success,
    required this.successSoft,
    required this.error,
    required this.errorSoft,
    required this.warning,
    required this.warningSoft,
  });

  factory AppColors.light({Color? primary}) => AppColors(
    canvas: AppPalette.lightCanvas,
    surface: AppPalette.lightSurface,
    surfaceAlt: AppPalette.lightSurfaceAlt,
    separator: AppPalette.lightSeparator,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    textTertiary: AppPalette.lightTextTertiary,
    primary: primary ?? AppPalette.lightPrimary,
    primaryPressed: AppPalette.lightPrimaryPressed,
    primarySoft: AppPalette.lightPrimarySoft,
    onPrimary: AppPalette.onLightPrimary,
    success: AppPalette.lightSuccess,
    successSoft: AppPalette.lightSuccessSoft,
    error: AppPalette.lightError,
    errorSoft: AppPalette.lightErrorSoft,
    warning: AppPalette.lightAccentGold,
    warningSoft: AppPalette.lightWarningSoft,
  );

  factory AppColors.dark({Color? primary}) => AppColors(
    canvas: AppPalette.darkCanvas,
    surface: AppPalette.darkSurface,
    surfaceAlt: AppPalette.darkSurfaceAlt,
    separator: AppPalette.darkSeparator,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    textTertiary: AppPalette.darkTextTertiary,
    primary: primary ?? AppPalette.darkPrimary,
    primaryPressed: AppPalette.darkPrimaryPressed,
    primarySoft: AppPalette.darkPrimarySoft,
    onPrimary: AppPalette.onDarkPrimary,
    success: AppPalette.darkSuccess,
    successSoft: AppPalette.darkSuccessSoft,
    error: AppPalette.darkError,
    errorSoft: AppPalette.darkErrorSoft,
    warning: AppPalette.darkAccentGold,
    warningSoft: AppPalette.darkWarningSoft,
  );

  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color separator;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color primary;
  final Color primaryPressed;
  final Color primarySoft;
  final Color onPrimary;
  final Color success;
  final Color successSoft;
  final Color error;
  final Color errorSoft;
  final Color warning;
  final Color warningSoft;

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? separator,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? primary,
    Color? primaryPressed,
    Color? primarySoft,
    Color? onPrimary,
    Color? success,
    Color? successSoft,
    Color? error,
    Color? errorSoft,
    Color? warning,
    Color? warningSoft,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      separator: separator ?? this.separator,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: c(canvas, other.canvas),
      surface: c(surface, other.surface),
      surfaceAlt: c(surfaceAlt, other.surfaceAlt),
      separator: c(separator, other.separator),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      primary: c(primary, other.primary),
      primaryPressed: c(primaryPressed, other.primaryPressed),
      primarySoft: c(primarySoft, other.primarySoft),
      onPrimary: c(onPrimary, other.onPrimary),
      success: c(success, other.success),
      successSoft: c(successSoft, other.successSoft),
      error: c(error, other.error),
      errorSoft: c(errorSoft, other.errorSoft),
      warning: c(warning, other.warning),
      warningSoft: c(warningSoft, other.warningSoft),
    );
  }
}

/// 4pt spacing grid. Never write a raw padding number in a widget.
abstract final class AppSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double base = 16;
  static const double l = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  /// Horizontal page padding: 20 on phones, 24 from tablet width up.
  static double page(double width) => width >= 600 ? xl : l;

  /// Comfortable reading measure for long-form content.
  static const double maxContentWidth = 720;
  static const double maxReadingWidth = 640;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16; // cards / surfaces (14–18 brand range)
  static const double xl = 18;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 280);
  static const Duration scoreCount = Duration(milliseconds: 900);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasis = Curves.easeOutBack;

  /// Honour the OS "reduce motion" switch everywhere.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}

abstract final class AppElevation {
  /// The only shadow in the product: sheets and the floating primary action.
  static List<BoxShadow> sheet(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x1A0E1420)
          : const Color(0x66000000),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}

extension AppColorsX on BuildContext {
  /// Semantic colours: `context.colors.success`.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light();

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Page padding that adapts to width.
  double get pagePadding => AppSpace.page(MediaQuery.sizeOf(this).width);

  bool get isTablet => MediaQuery.sizeOf(this).width >= 600;
}
