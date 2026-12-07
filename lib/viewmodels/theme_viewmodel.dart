// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kullanıcının seçtiği tema. [system] cihazın açık/koyu ayarını izler.
enum AppThemeMode {
  system('system', ThemeMode.system),
  light('light', ThemeMode.light),
  dark('dark', ThemeMode.dark);

  const AppThemeMode(this.code, this.themeMode);

  /// Saklanan değer.
  final String code;

  /// `MaterialApp.themeMode` için değer.
  final ThemeMode themeMode;

  static AppThemeMode fromCode(String? code) => AppThemeMode.values.firstWhere(
        (m) => m.code == code,
        orElse: () => AppThemeMode.system,
      );
}

/// Uygulama açılırken saklanan tema. `main()` önceden okuyup bu sağlayıcıyı
/// ezer; böylece ilk karede yanlış tema yanıp sönmez. Ezilmezse sistem.
final initialAppThemeModeProvider = Provider<AppThemeMode>(
  (ref) => AppThemeMode.system,
);

class ThemeViewModel extends Notifier<AppThemeMode> {
  static const _prefsKey = 'app_theme_v1';

  @override
  AppThemeMode build() => ref.read(initialAppThemeModeProvider);

  /// Saklanan tema seçimini okur. Eklenti yoksa (test ortamı) sistem.
  static Future<AppThemeMode> loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return AppThemeMode.fromCode(prefs.getString(_prefsKey));
    } catch (_) {
      return AppThemeMode.system;
    }
  }

  Future<void> setMode(AppThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mode == AppThemeMode.system) {
        await prefs.remove(_prefsKey);
      } else {
        await prefs.setString(_prefsKey, mode.code);
      }
    } catch (_) {
      // Test ortamı veya eklenti yok: seçim yalnızca bu oturumda geçerli.
    }
  }
}

final themeViewModelProvider =
    NotifierProvider<ThemeViewModel, AppThemeMode>(ThemeViewModel.new);
