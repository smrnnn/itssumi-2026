import 'api_client.dart';
import 'auth_service.dart';

class NutritionApiService {
  final String _token;

  final ApiClient _api = ApiClient();
  final AuthService _auth = AuthService();

  static const String _basePath = '/api/v1/children';

  NutritionApiService._(this._token);

  // Membuka service berdasarkan sesi JWT.
  static Future<NutritionApiService> open() async {
    final token = await AuthService().getToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    return NutritionApiService._(token);
  }

  // Memastikan sesi pengguna tetap sama.
  Future<void> _checkSession() async {
    if (await _auth.getToken() != _token) {
      throw const ApiException('Sesi pengguna telah berubah.', statusCode: 401);
    }
  }

  // Mengambil respons API dengan autentikasi.
  Future<Map<String, dynamic>> _request(String path) async {
    await _checkSession();

    final response = await _api.request('GET', path, token: _token);

    await _checkSession();

    if (response is! Map<String, dynamic>) {
      throw const ApiException('Format data gizi tidak valid.');
    }

    return response;
  }

  // ==========================================
  // ANGKA KECUKUPAN GIZI
  // ==========================================

  Future<Map<String, dynamic>> getAkg({required int childId}) async {
    if (childId <= 0) {
      throw const ApiException('ID anak tidak valid.');
    }

    return _request('$_basePath/$childId/nutrition/akg');
  }

  // ==========================================
  // PENILAIAN ANTROPOMETRI / Z-SCORE
  // ==========================================

  Future<Map<String, dynamic>> getAssessment({
    required int childId,
    required int recordId,
  }) async {
    if (childId <= 0 || recordId <= 0) {
      throw const ApiException('ID anak atau pengukuran tidak valid.');
    }

    final response = await _request(
      '$_basePath/$childId/nutrition/assessment/$recordId',
    );

    if (response['child_id'] != childId || response['record_id'] != recordId) {
      throw const ApiException(
        'Hasil penilaian tidak sesuai dengan data anak.',
      );
    }

    return response;
  }
}
