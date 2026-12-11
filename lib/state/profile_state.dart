import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The signed-in user's profile. Stored on this device for now;
/// Stage 6 moves it to the backend.
class ProfileState extends ChangeNotifier {
  static const _key = 'profile_v1';
  String? _uid;

  String name = '', phone = '', email = '', gender = '';
  String division = '', area = '', bloodGroup = '';
  String emergencyName = '', emergencyPhone = '';
  DateTime? dob;
  double? weight;
  bool available = true, hideFromSearch = false, phoneAfterAccept = true;
  bool phoneVerified = false, emailVerified = false;
  String? photoB64;

  Uint8List? get photo => photoB64 == null ? null : base64Decode(photoB64!);

  int get percent {
    final checks = [
      name.isNotEmpty, phone.isNotEmpty, bloodGroup.isNotEmpty,
      division.isNotEmpty, area.isNotEmpty, dob != null, gender.isNotEmpty,
      weight != null, emergencyPhone.isNotEmpty, photoB64 != null,
    ];
    return (checks.where((c) => c).length * 100 / checks.length).round();
  }

  Map<String, dynamic> _toJson() => {
        'name': name, 'phone': phone, 'email': email, 'gender': gender,
        'division': division, 'area': area, 'bloodGroup': bloodGroup,
        'emergencyName': emergencyName, 'emergencyPhone': emergencyPhone,
        'dob': dob?.toIso8601String(), 'weight': weight,
        'available': available, 'hideFromSearch': hideFromSearch,
        'phoneAfterAccept': phoneAfterAccept, 'photo': photoB64,
      };

  void _fromJson(Map<String, dynamic> m) {
    name = m['name'] ?? '';
    phone = m['phone'] ?? '';
    email = m['email'] ?? '';
    gender = m['gender'] ?? '';
    division = m['division'] ?? '';
    area = m['area'] ?? '';
    bloodGroup = m['bloodGroup'] ?? '';
    emergencyName = m['emergencyName'] ?? '';
    emergencyPhone = m['emergencyPhone'] ?? '';
    dob = m['dob'] == null ? null : DateTime.tryParse(m['dob']);
    weight = (m['weight'] as num?)?.toDouble();
    available = m['available'] ?? true;
    hideFromSearch = m['hideFromSearch'] ?? false;
    phoneAfterAccept = m['phoneAfterAccept'] ?? true;
    photoB64 = m['photo'];
  }

  /// Loads the profile that belongs to [uid] (empty if none yet).
  Future<void> loadFor(String uid) async {
    _uid = uid;
    _fromJson({});
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('${_key}_$uid');
      if (raw != null) _fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
    notifyListeners();
  }

  /// Forgets the current user's data from memory (on log out).
  void unload() {
    _uid = null;
    _fromJson({});
    notifyListeners();
  }

  Future<void> update(void Function(ProfileState p) change) async {
    change(this);
    notifyListeners();
    try {
      if (_uid == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('${_key}_$_uid', jsonEncode(_toJson()));
    } catch (_) {}
  }

  Future<void> clear() async {
    _fromJson({});
    notifyListeners();
    try {
      if (_uid == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_key}_$_uid');
    } catch (_) {}
  }
}
