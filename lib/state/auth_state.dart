import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Account {
  final String id, email, phone, salt, hash;
  const Account(this.id, this.email, this.phone, this.salt, this.hash);

  Map<String, dynamic> toJson() =>
      {'id': id, 'email': email, 'phone': phone, 'salt': salt, 'hash': hash};

  factory Account.fromJson(Map<String, dynamic> m) =>
      Account(m['id'], m['email'], m['phone'], m['salt'], m['hash']);
}

enum LoginResult { ok, notFound, wrongPassword }

/// Local accounts for testing. Passwords are salted and hashed, but this is
/// still on-device only. Stage 6 replaces it with real server-side sign-in.
class AuthState extends ChangeNotifier {
  static const _key = 'accounts_v1';
  static const adminEmail = 'admin@oneaid.com';
  static const _adminPassword = 'admin123'; // demo only, removed in Stage 6

  final List<Account> _accounts = [];
  String? currentId;
  bool isAdmin = false;

  bool get loggedIn => currentId != null;

  static String normalizePhone(String raw) {
    var p = raw.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (p.startsWith('+88')) p = p.substring(3);
    if (p.startsWith('88') && p.length == 13) p = p.substring(2);
    return p;
  }

  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        _accounts
          ..clear()
          ..addAll((jsonDecode(raw) as List)
              .map((e) => Account.fromJson(e as Map<String, dynamic>)));
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _key, jsonEncode(_accounts.map((a) => a.toJson()).toList()));
    } catch (_) {}
  }

  /// Returns null on success, or 'dup' if the email or phone is taken.
  Future<String?> register({
    required String email,
    required String phone,
    required String password,
  }) async {
    final e = email.trim().toLowerCase();
    final p = normalizePhone(phone);
    if (e == adminEmail || _accounts.any((a) => a.email == e || a.phone == p)) {
      return 'dup';
    }
    final salt = Random.secure().nextInt(1 << 31).toRadixString(36);
    final id = 'u${DateTime.now().microsecondsSinceEpoch}';
    _accounts.add(Account(id, e, p, salt, _hash(salt, password)));
    await _save();
    currentId = id;
    isAdmin = false;
    notifyListeners();
    return null;
  }

  Future<LoginResult> login(String identifier, String password) async {
    final id = identifier.trim().toLowerCase();
    if (id == adminEmail) {
      if (password != _adminPassword) return LoginResult.wrongPassword;
      currentId = 'admin';
      isAdmin = true;
      notifyListeners();
      return LoginResult.ok;
    }
    final phone = normalizePhone(identifier);
    final matches =
        _accounts.where((a) => a.email == id || a.phone == phone).toList();
    if (matches.isEmpty) return LoginResult.notFound;
    final a = matches.first;
    if (a.hash != _hash(a.salt, password)) return LoginResult.wrongPassword;
    currentId = a.id;
    isAdmin = false;
    notifyListeners();
    return LoginResult.ok;
  }

  void logout() {
    currentId = null;
    isAdmin = false;
    notifyListeners();
  }

  Future<void> deleteCurrent() async {
    _accounts.removeWhere((a) => a.id == currentId);
    await _save();
    logout();
  }
}
