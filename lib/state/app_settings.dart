import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide settings. Currently: the chosen language ('en' or 'bn').
class AppSettings extends ChangeNotifier {
  String lang = 'en';
  bool onboarded = false;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      lang = prefs.getString('lang') ?? 'en';
      onboarded = prefs.getBool('onboarded') ?? false;
    } catch (_) {
      lang = 'en';
    }
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    onboarded = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarded', true);
    } catch (_) {}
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
