import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/child_profile.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'child_api_service.dart';
import 'growth_api_service.dart';

class ChildService {
  final AuthService _auth = AuthService();

  // ==========================================
  // VALIDASI SESI
  // ==========================================

  Future<String> _requireToken() async {
    final token = await _auth.getToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    return token;
  }

  Future<void> _checkSession(String token) async {
    if (await _auth.getToken() != token) {
      throw const ApiException('Sesi pengguna telah berubah.', statusCode: 401);
    }
  }

  // ==========================================
  // MEMBACA DATA ANAK DARI DATABASE
  // ==========================================

  Future<ChildProfile?> getRemoteChildData() async {
    final token = await _requireToken();

    final childApi = await ChildApiService.open();

    await _checkSession(token);

    final child = await childApi.getChild();

    await _checkSession(token);

    if (child == null) {
      return null;
    }

    final childId = child['id'];

    if (childId is! int || childId <= 0) {
      throw const ApiException('ID profil anak tidak valid.');
    }

    final allergies = await childApi.getChildAllergies(childId);

    await _checkSession(token);

    final growthApi = await GrowthApiService.open();

    await _checkSession(token);

    final growthRecords = await growthApi.getRecords(childId);

    await _checkSession(token);

    return ChildProfile.fromApi(
      child: child,
      allergies: allergies,
      growthRecords: growthRecords,
    );
  }

  // ==========================================
  // REFERENSI ALERGEN DARI DATABASE
  // ==========================================

  Future<List<Map<String, dynamic>>> getRemoteAllergens() async {
    final token = await _requireToken();
    final childApi = await ChildApiService.open();

    await _checkSession(token);

    final allergens = await childApi.getAllergens();

    await _checkSession(token);

    return allergens;
  }

  // ==========================================
  // PENYIMPANAN LOKAL LAMA - SEMENTARA
  // ==========================================

  Future<String> _key() async {
    final email = await _auth.currentUserEmail();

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

    if (jsonString == null) {
      return null;
    }

    return ChildProfile.fromJson(
      Map<String, dynamic>.from(jsonDecode(jsonString) as Map),
    );
  }

  Future<void> clearChildData() async {
    final key = await _key();
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(key);
  }
}
