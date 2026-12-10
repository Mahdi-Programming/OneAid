import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide settings. Currently: the chosen language ('en' or 'bn').
class AppSettings extends ChangeNotifier {
  String lang = 'en';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      lang = prefs.getString('lang') ?? 'en';
    } catch (_) {
      lang = 'en';
    }
    notifyListeners();
  }

  Future<void> setLang(String value) async {
    lang = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lang', value);
    } catch (_) {}
  }
}
