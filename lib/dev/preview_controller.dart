import 'package:flutter/material.dart';

/// Dev-only preview switches: theme, locale, premium and text scale.
///
/// This exists so the UI can be reviewed in every state before any engine is
/// wired. Delete it once real providers own these values.
class PreviewController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _languageCode = 'en';
  bool _premium = false;
  double _textScale = 1;

  ThemeMode get themeMode => _themeMode;
  String get languageCode => _languageCode;
  Locale get locale => Locale(_languageCode);
  bool get premium => _premium;
  double get textScale => _textScale;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setLanguage(String code) {
    _languageCode = code;
    notifyListeners();
  }

  void setPremium(bool value) {
    _premium = value;
    notifyListeners();
  }

  void setTextScale(double value) {
    _textScale = value;
    notifyListeners();
  }
}

/// Makes the controller reachable from anywhere in the preview tree.
class PreviewScope extends InheritedNotifier<PreviewController> {
  const PreviewScope({
    super.key,
    required PreviewController controller,
    required super.child,
  }) : super(notifier: controller);

  static PreviewController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PreviewScope>();
    assert(scope != null, 'PreviewScope is missing above this widget');
    return scope!.notifier!;
  }
}
