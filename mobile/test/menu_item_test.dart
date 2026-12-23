import 'package:flutter_test/flutter_test.dart';
import 'package:itssumi/models/menu_item.dart';

Map<String, dynamic> fixture() => {
  'id': 42,
  'kategori_usia_id': 2,
  'kategori_usia_nama': 'Kategori uji',
  'nama': 'Menu pengujian',
  'jenis_menu': 'utama',
  'deskripsi': null,
  'foto_path': null,
  'tekstur': 'Tekstur uji',
  'durasi_menit': 15,
  'waktu_makan': null,
  'usia_min_bulan': 6,
  'usia_max_bulan': 11,
  'porsi_gram': 12.5,
  'energi_kkal': null,
  'protein_g': 0,
  'lemak_g': 1.25,
  'karbohidrat_g': null,
  'serat_g': null,
  'sumber_gizi': null,
};

void main() {
  test('Parse data backend dan pertahankan null berbeda dari nol', () {
    final menu = MenuItem.fromJson(fixture());
    expect(menu.id, 42);
    expect(menu.isMain, isTrue);
    expect(menu.ageLabel, '6–11 bulan');
    expect(menu.portionGrams, 12.5);
    expect(menu.energy, isNull);
    expect(menu.protein, 0);
    expect(menu.fat, 1.25);
  });

  test('Detail memuat bahan, cara membuat, dan alergen dari respons', () {
    final detail = MenuDetail.fromJson({
      ...fixture(),
      'cara_membuat': 'Langkah pengujian.',
      'bahan': [
        {
          'id': 1,
          'nama_bahan': 'Bahan uji',
          'jumlah': 12.5,
          'satuan': 'gram',
          'urutan': 1,
        },
      ],
      'alergen': [
        {'id': 3, 'nama': 'Alergen uji', 'keterangan': null},
      ],
    });
    expect(detail.menu.id, 42);
    expect(detail.ingredients.single.label, 'Bahan uji — 12,5 gram');
    expect(detail.instructions, 'Langkah pengujian.');
    expect(detail.allergens.single.id, 3);
  });

  test('Respons dengan jenis menu tidak valid ditolak', () {
    expect(
      () => MenuItem.fromJson({...fixture(), 'jenis_menu': 'lain'}),
      throwsFormatException,
    );
  });

  test('Daftar alergen wajib tersedia pada respons detail', () {
    expect(
      () => MenuDetail.fromJson({...fixture(), 'bahan': [], 'alergen': null}),
      throwsFormatException,
    );
  });

  test('Format angka membedakan nol dan nilai yang belum tersedia', () {
    expect(formatMenuNumber(0), '0');
    expect(formatMenuNumber(null), '—');
    expect(formatMenuNumber(100), '100');
    expect(formatMenuNumber(12.5), '12,5');
  });
}
