import 'api_client.dart';
import 'auth_service.dart';

class ChildApiService {
  final String _token;
  final ApiClient _api = ApiClient();
  final AuthService _auth = AuthService();

  static const String _basePath = '/api/v1';

  ChildApiService._(this._token);

  // Membuka service menggunakan sesi pengguna saat ini.
  static Future<ChildApiService> open() async {
    final token = await AuthService().getToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    return ChildApiService._(token);
  }

  // Memastikan sesi tidak berubah selama permintaan.
  Future<void> _checkSession() async {
    if (await _auth.getToken() != _token) {
      throw const ApiException('Sesi pengguna telah berubah.', statusCode: 401);
    }
  }

  // Mengirim permintaan dengan token JWT.
  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    await _checkSession();

    final response = await _api.request(
      method,
      path,
      body: body,
      token: _token,
    );

    await _checkSession();

    return response;
  }

  // Memastikan respons berbentuk objek JSON.
  Map<String, dynamic> _asMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Format data anak tidak valid.');
    }

    return data;
  }

  // Memastikan respons berbentuk daftar JSON.
  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is! List) {
      throw const ApiException('Format daftar data tidak valid.');
    }

    return data.map(_asMap).toList();
  }

  // Mengubah tanggal ke format YYYY-MM-DD.
  static String formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Mengubah pilihan jenis kelamin sesuai format API.
  static String _genderCode(String gender) {
    switch (gender) {
      case 'L':
      case 'Laki-laki':
        return 'L';

      case 'P':
      case 'Perempuan':
        return 'P';

      default:
        throw const ApiException('Jenis kelamin tidak valid.');
    }
  }

  // ==========================================
  // PROFIL ANAK
  // ==========================================

  // Mengambil daftar anak milik pengguna.
  Future<List<Map<String, dynamic>>> getChildren() async {
    final response = await _request('GET', '$_basePath/children');

    return _asList(response);
  }

  // Mengambil satu profil anak.
  Future<Map<String, dynamic>?> getChild() async {
    final children = await getChildren();

    if (children.isEmpty) {
      return null;
    }

    if (children.length != 1) {
      throw const ApiException('Jumlah profil anak tidak sesuai.');
    }

    return children.first;
  }

  // Mengambil detail anak berdasarkan ID.
  Future<Map<String, dynamic>> getChildDetail(int childId) async {
    final response = await _request('GET', '$_basePath/children/$childId');

    return _asMap(response);
  }

  // Membuat profil anak baru.
  Future<Map<String, dynamic>> createChild({
    required String name,
    required DateTime birthDate,
    required String gender,
  }) async {
    final response = await _request(
      'POST',
      '$_basePath/children',
      body: {
        'nama': name.trim(),
        'tanggal_lahir': formatDate(birthDate),
        'jenis_kelamin': _genderCode(gender),
      },
    );

    return _asMap(response);
  }

  // Memperbarui profil anak.
  Future<Map<String, dynamic>> updateChild({
    required int childId,
    required String name,
    required DateTime birthDate,
    required String gender,
  }) async {
    final response = await _request(
      'PATCH',
      '$_basePath/children/$childId',
      body: {
        'nama': name.trim(),
        'tanggal_lahir': formatDate(birthDate),
        'jenis_kelamin': _genderCode(gender),
      },
    );

    return _asMap(response);
  }

  // ==========================================
  // ALERGI ANAK
  // ==========================================

  // Mengambil referensi alergen dari database.
  Future<List<Map<String, dynamic>>> getAllergens() async {
    final response = await _request('GET', '$_basePath/allergens');

    return _asList(response);
  }

  // Mengambil daftar alergi milik anak.
  Future<List<Map<String, dynamic>>> getChildAllergies(int childId) async {
    final response = await _request(
      'GET',
      '$_basePath/children/$childId/allergies',
    );

    return _asList(response);
  }

  // Menyimpan atau memperbarui alergi anak.
  Future<List<Map<String, dynamic>>> saveChildAllergies({
    required int childId,
    required List<int> allergenIds,
  }) async {
    if (allergenIds.any((id) => id <= 0) ||
        allergenIds.toSet().length != allergenIds.length) {
      throw const ApiException('Daftar alergen tidak valid.');
    }

    final response = await _request(
      'PUT',
      '$_basePath/children/$childId/allergies',
      body: {'alergen_ids': allergenIds},
    );

    return _asList(response);
  }
}
