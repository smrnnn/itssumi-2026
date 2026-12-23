import 'package:flutter_test/flutter_test.dart';
import 'package:itssumi/models/recommendation_result.dart';

Map<String, dynamic> resultFixture({
  String status = 'menu_belum_tersedia',
  int age = 12,
  List<Map<String, dynamic>> menus = const [],
}) => {
  'child_id': 1,
  'usia_bulan': age,
  'status': status,
  'alasan': 'Respons pengujian',
  'menus': menus,
  'catatan': 'Data sintetis untuk unit test.',
};

Map<String, dynamic> menuFixture() => {
  'id': 10,
  'nama': 'Kandidat pengujian',
  'jenis_menu': 'utama',
  'tekstur': 'Tekstur uji',
  'foto_path': null,
  'porsi_gram': 10,
  'energi_kkal': 1,
  'protein_g': 0,
  'lemak_g': 0,
  'karbohidrat_g': 0,
  'serat_g': 0,
  'sumber_gizi': 'Fixture pengujian',
  'alergen_ids': <int>[2],
  'kontribusi_akg_persen': {'energi': 0.5, 'protein': null},
};

void main() {
  test('Request menggunakan nama field dan boolean sesuai schema FastAPI', () {
    final answers = RecommendationAnswers(
      allergyConfirmed: true,
      otherKnownAllergy: false,
      clinicalConcern: true,
      feedingReady: false,
      allergenIds: [1, 2],
    );
    expect(answers.toJson(), {
      'allergy_confirmed': true,
      'other_known_allergy': false,
      'clinical_concern': true,
      'feeding_ready': false,
      'alergen_ids': [1, 2],
    });
  });

  test('Status menu belum tersedia bukan kandidat', () {
    final result = RecommendationResult.fromJson(resultFixture());
    expect(result.hasCandidates, isFalse);
    expect(result.menus, isEmpty);
    expect(result.status, 'menu_belum_tersedia');
  });

  test('Kandidat beserta persentase dan nilai kosong dibaca dari server', () {
    final result = RecommendationResult.fromJson(
      resultFixture(status: 'berhasil', menus: [menuFixture()]),
    );
    expect(result.hasCandidates, isTrue);
    expect(result.menus.single.id, 10);
    expect(result.menus.single.allergenIds, [2]);
    expect(result.menus.single.contributions['energi'], 0.5);
    expect(result.menus.single.contributions['protein'], isNull);
  });

  test('Status perlu peninjauan tidak boleh membawa kandidat', () {
    expect(
      () => RecommendationResult.fromJson(
        resultFixture(status: 'perlu_peninjauan', menus: [menuFixture()]),
      ),
      throwsFormatException,
    );
  });

  test('Kandidat pada usia di bawah enam bulan ditolak', () {
    expect(
      () => RecommendationResult.fromJson(
        resultFixture(status: 'berhasil', age: 5, menus: [menuFixture()]),
      ),
      throwsFormatException,
    );
  });

  test('Persentase negatif tidak dianggap nilai sah', () {
    final menu = menuFixture();
    menu['kontribusi_akg_persen'] = {'energi': -5};
    expect(() => RecommendedMenu.fromJson(menu), throwsFormatException);
  });
}
