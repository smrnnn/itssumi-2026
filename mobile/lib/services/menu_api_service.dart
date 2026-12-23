import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/menu_item.dart';
import '../models/recommendation_result.dart';
import 'api_client.dart';
import 'auth_service.dart';

class MenuApiService {
  MenuApiService._(this._token);

  final String _token;
  final _auth = AuthService();
  final _api = ApiClient();

  static const _basePath = '/api/v1/menus';
  static const pageSize = 30;

  static Future<MenuApiService> open() async {
    final token = await AuthService().getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi berakhir. Masuk kembali.',
        statusCode: 401,
      );
    }
    return MenuApiService._(token);
  }

  Future<void> ensureSession() async {
    if (await _auth.getToken() != _token) {
      throw const ApiException(
        'Sesi akun berubah. Masuk kembali.',
        statusCode: 401,
      );
    }
  }

  Future<dynamic> _get(String path, {Map<String, String>? query}) async {
    await ensureSession();
    final response = await _api.request(
      'GET',
      path,
      query: query,
      token: _token,
    );
    await ensureSession();
    return response;
  }

  Future<List<MenuItem>> listMenus({
    required String type,
    int offset = 0,
  }) async {
    final result = await _get(
      _basePath,
      query: {'jenis_menu': type, 'limit': '$pageSize', 'offset': '$offset'},
    );
    try {
      if (result is! List) {
        throw const FormatException('Daftar menu tidak valid.');
      }
      return result
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Data menu tidak valid.');
            }
            final menu = MenuItem.fromJson(item);
            if (menu.type != type) {
              throw const FormatException('Kategori menu tidak sesuai.');
            }
            return menu;
          })
          .toList(growable: false);
    } on FormatException {
      throw const ApiException('Respons daftar menu tidak valid.');
    }
  }

  Future<Uint8List?> getPhoto(int menuId) async {
    const maxBytes = 2 * 1024 * 1024;
    await ensureSession();
    final uri = ApiClient.baseUri.replace(path: '$_basePath/$menuId/photo');
    final client = http.Client();
    try {
      Future<Uint8List?> download() async {
        final request = http.Request('GET', uri);
        request.followRedirects = false;
        request.headers.addAll({
          'Accept': 'image/jpeg, image/png, image/webp',
          'Authorization': 'Bearer $_token',
        });
        final response = await client.send(request);
        if (response.statusCode == 404) return null;
        if (response.statusCode != 200) {
          throw ApiException(
            'Foto menu tidak dapat dimuat.',
            statusCode: response.statusCode,
          );
        }

        final type = response.headers['content-type']?.split(';').first.trim();
        if (!const {'image/jpeg', 'image/png', 'image/webp'}.contains(type)) {
          throw const ApiException('Format foto menu tidak valid.');
        }
        final length = response.contentLength;
        if (length != null && (length <= 0 || length > maxBytes)) {
          throw const ApiException('Ukuran foto menu tidak valid.');
        }
        final buffer = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          if (buffer.length + chunk.length > maxBytes) {
            throw const ApiException('Ukuran foto menu melebihi batas.');
          }
          buffer.add(chunk);
        }
        if (buffer.isEmpty) {
          throw const ApiException('Foto menu kosong.');
        }
        return buffer.takeBytes();
      }

      final bytes = await download().timeout(ApiClient.timeout);
      await ensureSession();
      return bytes;
    } finally {
      client.close();
    }
  }

  Future<List<MenuAllergen>> getChildAllergens(int childId) async {
    final result = await _get('/api/v1/children/$childId/allergies');
    try {
      if (result is! List) {
        throw const FormatException('Daftar alergi tidak valid.');
      }
      final allergens = result
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Data alergi tidak valid.');
            }
            return MenuAllergen.fromJson(item);
          })
          .toList(growable: false);
      final ids = allergens.map((item) => item.id).toSet();
      if (ids.length != allergens.length || ids.any((id) => id <= 0)) {
        throw const FormatException('ID alergi tidak valid.');
      }
      return allergens;
    } on FormatException {
      throw const ApiException('Respons alergi anak tidak valid.');
    }
  }

  Future<RecommendationResult> recommend({
    required int childId,
    required RecommendationAnswers answers,
  }) async {
    await ensureSession();
    final result = await _api.request(
      'POST',
      '/api/v1/children/$childId/nutrition/recommendations',
      body: answers.toJson(),
      token: _token,
    );
    await ensureSession();
    try {
      if (result is! Map<String, dynamic>) {
        throw const FormatException('Respons rekomendasi tidak valid.');
      }
      final recommendation = RecommendationResult.fromJson(result);
      if (recommendation.childId != childId) {
        throw const FormatException('Identitas anak tidak sesuai.');
      }
      if (recommendation.hasCandidates) {
        if (!answers.allergyConfirmed ||
            answers.otherKnownAllergy ||
            answers.clinicalConcern ||
            !answers.feedingReady ||
            recommendation.menus.any(
              (menu) => menu.allergenIds.any(answers.allergenIds.contains),
            )) {
          throw const FormatException('Kandidat tidak sesuai konfirmasi.');
        }
      }
      return recommendation;
    } on FormatException {
      throw const ApiException('Respons rekomendasi tidak valid.');
    }
  }

  Future<MenuDetail> getMenu(int id) async {
    final result = await _get('$_basePath/$id');
    try {
      if (result is! Map<String, dynamic>) {
        throw const FormatException('Detail menu tidak valid.');
      }
      final detail = MenuDetail.fromJson(result);
      if (detail.menu.id != id) {
        throw const FormatException('ID menu tidak sesuai.');
      }
      return detail;
    } on FormatException {
      throw const ApiException('Respons detail menu tidak valid.');
    }
  }
}
