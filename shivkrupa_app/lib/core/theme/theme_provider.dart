import 'package:flutter/material.dart';

/// Light/dark ThemeData selection. The toggle itself is Phase 2, and
/// defaults to light rather than system: the real website has no dark
/// mode and every screen is built against the light brand palette (some
/// hardcoded, matching the site exactly), so following system dark mode
/// today would render an inconsistent, half-themed UI rather than a
/// proper dark experience. See FLUTTER_APP_SPEC.md §3/§7.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}
