import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/child_profile.dart';
import 'auth_service.dart';

// Data demo disimpan TERPISAH per email. Ini belum menjadi penyimpanan aman produksi.
class ChildService {
  Future<String> _key() async {
    final email = await AuthService().currentUserEmail();
    if (email == null || email.isEmpty) {
      throw StateError('Sesi berakhir. Silakan login kembali.');
    }
    return 'childData:user:${base64Url.encode(utf8.encode(email))}';
  }

  Future<void> saveChildData(ChildProfile profile) async {
    final key = await _key();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(profile.toJson()));
  }

  Future<ChildProfile?> getChildData() async {
    final key = await _key();
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(key);
    if (jsonString == null) return null;
    return ChildProfile.fromJson(Map<String, dynamic>.from(jsonDecode(jsonString) as Map));
  }

  Future<void> clearChildData() async {
    final key = await _key();
    (await SharedPreferences.getInstance()).remove(key);
  }
}
