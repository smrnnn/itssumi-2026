import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'itssumi_access_token';

  final ApiClient _api = ApiClient();

  static const String _basePath = '/api/v1/auth';

  // Mengambil token JWT.
  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  // Registrasi pengguna baru.
  Future<bool> register(
    String email,
    String password, {
    required String name,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _api.request(
        'POST',
        '$_basePath/register',
        body: {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      // Jika registrasi menghasilkan token,
      // jangan gunakan sebagai sesi login otomatis.
      if (response is Map<String, dynamic>) {
        final token = response['access_token'];

        if (token is String && token.isNotEmpty) {
          try {
            await _api.request('POST', '$_basePath/logout', token: token);
          } on ApiException {
            // Akun sudah dibuat. Token tidak disimpan
            // dan akan kedaluwarsa sesuai batas server.
          }
        }
      }

      return true;
    } on ApiException catch (error) {
      if (error.statusCode == 409) {
        return false;
      }

      rethrow;
    }
  }

  // Login menggunakan akun dari database.
  Future<bool> login(String email, String password) async {
    try {
      final response = await _api.request(
        'POST',
        '$_basePath/login',
        body: {'email': email.trim().toLowerCase(), 'password': password},
      );

      if (response is! Map<String, dynamic>) {
        throw const ApiException('Respons autentikasi tidak valid.');
      }

      final token = response['access_token'];

      if (token is! String || token.isEmpty) {
        throw const ApiException('Token autentikasi tidak tersedia.');
      }

      await _storage.write(key: _tokenKey, value: token);

      return true;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        return false;
      }

      rethrow;
    }
  }

  // Memperbarui sesi untuk akun yang sama, tanpa menyimpan password.
  Future<String> reauthenticate({
    required String previousToken,
    required int userId,
    required String email,
    required String password,
  }) async {
    final before = await getToken();
    if (before != null && before != previousToken) {
      throw const ApiException('Sesi akun berubah. Buka ulang halaman.');
    }

    final response = await _api.request(
      'POST',
      '$_basePath/login',
      body: {'email': email.trim().toLowerCase(), 'password': password},
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException('Respons autentikasi tidak valid.');
    }

    final token = response['access_token'];
    final user = response['user'];
    if (token is! String ||
        token.isEmpty ||
        user is! Map<String, dynamic> ||
        user['id'] != userId ||
        user['email'] != email.trim().toLowerCase()) {
      throw const ApiException('Identitas akun tidak sesuai.');
    }

    final current = await getToken();
    if (current != before && current != null) {
      throw const ApiException('Sesi akun berubah. Buka ulang halaman.');
    }

    await _storage.write(key: _tokenKey, value: token);
    return token;
  }

  // Mengambil profil pengguna dari FastAPI.
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await _api.request('GET', '$_basePath/me', token: token);

      if (response is! Map<String, dynamic> || response['email'] is! String) {
        throw const ApiException('Respons profil pengguna tidak valid.');
      }

      if (await getToken() != token) {
        return null;
      }

      return response;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        if (await getToken() == token) {
          await _storage.delete(key: _tokenKey);
        }

        return null;
      }

      rethrow;
    }
  }

  // Mempertahankan kompatibilitas dengan halaman lama.
  Future<String?> currentUserEmail() async {
    final user = await getCurrentUser();
    return user?['email'] as String?;
  }

  // Memeriksa sesi login ke server.
  Future<bool> isLoggedIn() async {
    return (await getCurrentUser()) != null;
  }

  // Logout dan pembatalan sesi JWT.
  Future<void> logout() async {
    final token = await getToken();

    if (token != null && token.isNotEmpty) {
      try {
        await _api.request('POST', '$_basePath/logout', token: token);
      } on ApiException catch (error) {
        if (error.statusCode != 401) {
          rethrow;
        }
      }
    }

    if (await getToken() == token) {
      await _storage.delete(key: _tokenKey);
    }
  }

  Future<void> updateName(String token, String name) async {
    if (await getToken() != token) {
      throw const ApiException('Sesi berubah. Muat ulang profil.');
    }
    await _api.request(
      'PATCH',
      '/api/v1/profile',
      token: token,
      body: {'name': name.trim()},
    );
    if (await getToken() != token) {
      throw const ApiException('Muat ulang profil untuk memeriksa perubahan.');
    }
  }

  Future<void> changePassword(
    String token,
    String current,
    String next,
    String confirmation,
  ) async {
    if (await getToken() != token) {
      throw const ApiException('Sesi berubah. Muat ulang profil.');
    }
    await _api.request(
      'PUT',
      '/api/v1/profile/password',
      token: token,
      body: {
        'current_password': current,
        'new_password': next,
        'new_password_confirmation': confirmation,
      },
    );
    if (await getToken() != token) {
      throw const ApiException(
        'Sesi berubah. Masuk kembali dengan kata sandi baru.',
      );
    }
    await _storage.delete(key: _tokenKey);
  }
}
