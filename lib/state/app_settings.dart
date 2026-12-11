import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide settings. Currently: the chosen language ('en' or 'bn').
class AppSettings extends ChangeNotifier {
  String lang = 'en';
  bool onboarded = false;
  DateTime? lastDonation;
  String? _uid;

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

  Future<void> setLastDonation(DateTime d) async {
    lastDonation = d;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_uid != null) {
        await prefs.setString('lastDonation_$_uid', d.toIso8601String());
      }
    } catch (_) {}
  }

  Future<void> loadUser(String uid) async {
    _uid = uid;
    lastDonation = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ld = prefs.getString('lastDonation_$uid');
      lastDonation = ld == null ? null : DateTime.tryParse(ld);
    } catch (_) {}
    notifyListeners();
  }

  void unloadUser() {
    _uid = null;
    lastDonation = null;
    notifyListeners();
  }

  Future<void> resetUserData() async {
    lastDonation = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_uid != null) await prefs.remove('lastDonation_$_uid');
    } catch (_) {}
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
