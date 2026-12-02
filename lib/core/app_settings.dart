import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global, persisted settings: theme, language, rating.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  ThemeMode themeMode = ThemeMode.dark;
  Locale locale = const Locale('en');
  int rating = 0;

  bool get isLight => themeMode == ThemeMode.light;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      themeMode =
          p.getString('theme') == 'light' ? ThemeMode.light : ThemeMode.dark;
      final lang = p.getString('lang') ?? 'en';
      locale = Locale(['en', 'fr', 'ar'].contains(lang) ? lang : 'en');
      rating = p.getInt('rating') ?? 0;
    } catch (_) {}
  }

  Future<void> setLight(bool v) async {
    themeMode = v ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance())
          .setString('theme', v ? 'light' : 'dark');
    } catch (_) {}
  }

  Future<void> setLanguage(String code) async {
    locale = Locale(code);
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setString('lang', code);
    } catch (_) {}
  }

  Future<void> setRating(int v) async {
    rating = v;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setInt('rating', v);
    } catch (_) {}
  }
}
