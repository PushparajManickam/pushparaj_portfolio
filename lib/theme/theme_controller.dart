import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this.preferences)
      : mode = switch (preferences.getString('theme_mode')) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };

  final SharedPreferences preferences;
  ThemeMode mode;

  Future<void> toggle(Brightness brightness) async {
    mode = brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await preferences.setString('theme_mode', mode.name);
  }
}
