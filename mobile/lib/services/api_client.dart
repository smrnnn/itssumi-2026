import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  // True hanya jika status berasal dari respons HTTP server.
  final bool fromServer;

  const ApiException(this.message, {this.statusCode, this.fromServer = false});

  @override
  String toString() => message;
}

class ApiClient {
  static const String _configuredUrl = String.fromEnvironment('API_BASE_URL');

  static const Duration timeout = Duration(seconds: 15);

  static Uri get baseUri {
    final url = _configuredUrl.isNotEmpty
        ? _configuredUrl
        : (kDebugMode ? 'http://10.0.2.2:8000' : '');

    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const ApiException('Alamat API belum valid.');
    }

    final localDebug =
        kDebugMode &&
        uri.scheme == 'http' &&
        uri.host == '10.0.2.2' &&
        uri.port == 8000;

    if (uri.scheme != 'https' && !localDebug) {
      throw const ApiException('Koneksi API wajib menggunakan HTTPS.');
    }

    return uri;
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    String? token,
  }) async {
    final uri = baseUri.replace(path: path, queryParameters: query);

    final client = http.Client();

    try {
      final request = http.Request(method, uri);

      request.followRedirects = false;

      request.headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _errorMessage(response.statusCode),
          statusCode: response.statusCode,
          fromServer: true,
        );
      }

      if (response.bodyBytes.isEmpty) {
        return null;
      }

      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const ApiException('Koneksi terlalu lama. Silakan coba kembali.');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw const ApiException('Respons server tidak valid.');
    } finally {
      client.close();
    }
  }

  static String _errorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Permintaan tidak valid.';
      case 401:
        return 'Autentikasi gagal atau sesi berakhir.';
      case 403:
        return 'Akses tidak diizinkan.';
      case 404:
        return 'Data tidak ditemukan.';
      case 409:
        return 'Data sudah terdaftar atau terjadi konflik.';
      case 422:
        return 'Periksa kembali data yang dimasukkan.';
      case 429:
        return 'Terlalu banyak percobaan. Coba kembali nanti.';
      default:
        return 'Terjadi kesalahan pada server.';
    }
  }
}
