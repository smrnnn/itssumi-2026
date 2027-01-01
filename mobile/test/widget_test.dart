import 'package:flutter_test/flutter_test.dart';
import 'package:itssumi/models/child_profile.dart';
import 'package:itssumi/models/nutrition_result.dart';

void main() {
  final row = <String, dynamic>{
    'id': 8,
    'child_id': 5,
    'tanggal_pengukuran': '2026-10-03',
    'berat_badan': 12,
    'tinggi_badan': 92.5,
    'posisi_pengukuran': 'berdiri',
    'tempat_pengukuran': null,
  };
  final summary = <String, dynamic>{
    'record_id': 8,
    'child_id': 5,
    'tanggal_pengukuran': '2026-10-03',
    'usia_bulan': 30,
    'label': 'Sesuai usia',
    'status': 'sesuai_usia',
    'ringkasan': 'Dalam rentang acuan.',
    'catatan': null,
    'fokus_gizi': <String>[],
  };
  ChildProfile profile(List<Map<String, dynamic>> rows) => ChildProfile.fromApi(
    child: {
      'id': 5,
      'nama': 'Uji',
      'tanggal_lahir': '2024-04-03',
      'jenis_kelamin': 'P',
    },
    allergies: [],
    growthRecords: rows,
  );
  AssessmentResult parse(Map<String, dynamic> data) =>
      AssessmentResult.fromApi(data, expectedChildId: 5, expectedRecordId: 8);
  test('Respons tanpa kondisi, catatan, dan tempat', () {
    final record = GrowthRecord.fromApi(row);
    expect(record.conditions, isEmpty);
    expect(record.note, isEmpty);
    expect(record.facility, isEmpty);
  });
  test('Catatan lama tetap terbaca', () {
    expect(
      GrowthRecord.fromApi({
        ...row,
        'kondisi_anak': ['Aktif'],
      }).conditions,
      ['Aktif'],
    );
  });
  test('Tanggal sama diurutkan menurut ID', () {
    final child = profile([
      {...row, 'id': 9},
      row,
      {...row, 'id': 12, 'tanggal_pengukuran': '2026-09-01'},
    ]);
    expect(child.latestRecord?.id, 9);
    expect(child.history.first.id, 12);
  });
  test('Tolak pengukuran milik anak lain', () {
    expect(
      () => profile([
        {...row, 'child_id': 6},
      ]),
      throwsFormatException,
    );
  });
  test('Ringkasan tanpa nilai teknis', () {
    expect(parse(summary).summary, 'Dalam rentang acuan.');
    expect(parse(summary).note, isNull);
  });
  test('Tolak hasil yang keliru', () {
    expect(() => parse({...summary, 'record_id': 2}), throwsFormatException);
    expect(() => parse({...summary, 'child_id': 2}), throwsFormatException);
    expect(
      () => parse({...summary, 'status': 'unknown'}),
      throwsFormatException,
    );
  });
  test('Profil tanpa pengukuran tidak diberi nilai nol', () {
    final child = profile([]);
    expect(child.latestRecord, isNull);
    expect(child.weight, isEmpty);
    expect(child.height, isEmpty);
  });
}
