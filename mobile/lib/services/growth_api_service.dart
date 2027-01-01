import 'api_client.dart';
import 'auth_service.dart';
import 'child_api_service.dart';

class GrowthApiService {
  final String _token;
  final ApiClient _api = ApiClient();
  final AuthService _auth = AuthService();

  static const String _basePath = '/api/v1/children';

  GrowthApiService._(this._token);

  static Future<GrowthApiService> open() async {
    final token = await AuthService().getToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    return GrowthApiService._(token);
  }

  Future<void> _checkSession() async {
    if (await _auth.getToken() != _token) {
      throw const ApiException('Sesi pengguna telah berubah.', statusCode: 401);
    }
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    await _checkSession();

    final response = await _api.request(
      method,
      path,
      token: _token,
      body: body,
      query: query,
    );

    await _checkSession();

    return response;
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Format data pertumbuhan tidak valid.');
    }

    return data;
  }

  List<Map<String, dynamic>> _asList(dynamic data) {
    if (data is! List) {
      throw const ApiException('Format riwayat pertumbuhan tidak valid.');
    }

    return data.map(_asMap).toList();
  }

  String _growthPath(int childId) {
    return '$_basePath/$childId/growth';
  }

  Map<String, dynamic> _measurementBody({
    required DateTime measurementDate,
    required double weight,
    required double height,
    String? position,
    String? facility,
    bool editing = false,
  }) {
    if (!weight.isFinite || !height.isFinite || weight <= 0 || height <= 0) {
      throw const ApiException(
        'Berat dan tinggi badan harus berupa angka positif.',
      );
    }

    if (position != null && position != 'terlentang' && position != 'berdiri') {
      throw const ApiException('Pilih posisi pengukuran yang valid.');
    }

    final body = <String, dynamic>{
      'tanggal_pengukuran': ChildApiService.formatDate(measurementDate),
      'berat_badan': weight,
      'tinggi_badan': height,
    };

    if (position != null) {
      body['posisi_pengukuran'] = position;
    }

    final trimmedFacility = facility?.trim();
    if (trimmedFacility != null && trimmedFacility.isNotEmpty) {
      body['tempat_pengukuran'] = trimmedFacility;
    } else if (editing) {
      body['tempat_pengukuran'] = null;
    }

    return body;
  }

  // ==========================================
  // RIWAYAT PERTUMBUHAN + FILTER
  // ==========================================

  Future<List<Map<String, dynamic>>> getRecords(
    int childId, {
    int? month,
    int? year,
    DateTime? from,
    DateTime? to,
  }) async {
    const limit = 200;
    var offset = 0;

    final records = <Map<String, dynamic>>[];
    final existingIds = <int>{};

    while (true) {
      final query = <String, String>{
        'limit': limit.toString(),
        'offset': offset.toString(),
      };

      if (month != null) query['month'] = month.toString();
      if (year != null) query['year'] = year.toString();
      if (from != null) query['from'] = ChildApiService.formatDate(from);
      if (to != null) query['to'] = ChildApiService.formatDate(to);

      final response = await _request(
        'GET',
        _growthPath(childId),
        query: query,
      );

      final page = _asList(response);

      if (page.length > limit) {
        throw const ApiException('Jumlah data pada halaman tidak valid.');
      }

      for (final record in page) {
        final id = record['id'];

        if (id is! int || id <= 0) {
          throw const ApiException('ID riwayat tidak valid.');
        }

        if (record['child_id'] != childId) {
          throw const ApiException('Kepemilikan riwayat tidak sesuai.');
        }

        if (!existingIds.add(id)) {
          throw const ApiException(
            'Riwayat berubah saat dimuat. Silakan coba kembali.',
          );
        }

        records.add(record);
      }

      if (page.length < limit) {
        break;
      }

      offset += page.length;
    }

    return records;
  }

  // ==========================================
  // DETAIL PENGUKURAN
  // ==========================================

  Future<Map<String, dynamic>> getRecord({
    required int childId,
    required int recordId,
  }) async {
    final response = await _request('GET', '${_growthPath(childId)}/$recordId');

    return _asMap(response);
  }

  // ==========================================
  // TAMBAH PENGUKURAN
  // ==========================================

  Future<Map<String, dynamic>> createRecord({
    required int childId,
    required DateTime measurementDate,
    required double weight,
    required double height,
    String? position,
    String? facility,
  }) async {
    final response = await _request(
      'POST',
      _growthPath(childId),
      body: _measurementBody(
        measurementDate: measurementDate,
        weight: weight,
        height: height,
        position: position,
        facility: facility,
      ),
    );

    return _asMap(response);
  }

  // ==========================================
  // KOREKSI PENGUKURAN
  // ==========================================

  Future<Map<String, dynamic>> updateRecord({
    required int childId,
    required int recordId,
    required DateTime measurementDate,
    required double weight,
    required double height,
    String? position,
    String? facility,
  }) async {
    final response = await _request(
      'PATCH',
      '${_growthPath(childId)}/$recordId',
      body: _measurementBody(
        measurementDate: measurementDate,
        weight: weight,
        height: height,
        position: position,
        facility: facility,
        editing: true,
      ),
    );

    return _asMap(response);
  }
}
