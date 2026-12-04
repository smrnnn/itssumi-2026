import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Penyimpanan akun DEMO lokal. Untuk produksi pindahkan autentikasi ke Laravel API.
class AuthService {
  static const _usersKey = 'demo_users_v2';
  static const _activeKey = 'active_user_email_v2';
  static const _legacyEmail = 'userEmail';
  static const _legacyPassword = 'userPassword';

  String _normalize(String email) => email.trim().toLowerCase();
  String _hash(String salt, String password) => sha256.convert(utf8.encode('$salt:$password')).toString();
  String _salt() {
    final rnd = Random.secure();
    return List.generate(24, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }

  Future<Map<String, dynamic>> _readUsers(SharedPreferences prefs) async {
    final value = prefs.getString(_usersKey);
    final users = value == null ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(value) as Map);
    // Migrasikan akun demo versi lama (tanpa menghapus data anak lama secara otomatis).
    final email = prefs.getString(_legacyEmail);
    final password = prefs.getString(_legacyPassword);
    if (email != null && password != null) {
      final id = _normalize(email);
      if (!users.containsKey(id)) {
        final salt = _salt();
        users[id] = {'salt': salt, 'hash': _hash(salt, password)};
        await prefs.setString(_usersKey, jsonEncode(users));
      }
      await prefs.remove(_legacyEmail);
      await prefs.remove(_legacyPassword);
    }
    return users;
  }

  Future<bool> register(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _readUsers(prefs);
    final id = _normalize(email);
    if (id.isEmpty || users.containsKey(id)) return false;
    final salt = _salt();
    users[id] = {'salt': salt, 'hash': _hash(salt, password)};
    await prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _readUsers(prefs);
    final id = _normalize(email);
    final record = users[id];
    if (record is! Map) return false;
    if (record['hash'] != _hash(record['salt'].toString(), password)) return false;
    await prefs.setString(_activeKey, id);
    await prefs.setBool('isLoggedIn', true);
    return true;
  }

  Future<String?> currentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('isLoggedIn') ?? false)) return null;
    return prefs.getString(_activeKey);
  }

  Future<bool> isLoggedIn() async => (await currentUserEmail()) != null;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeKey);
    await prefs.setBool('isLoggedIn', false);
  }
}
