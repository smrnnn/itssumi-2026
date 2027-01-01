import 'package:flutter_test/flutter_test.dart';
import 'package:itssumi/models/menu_item.dart';
import 'package:itssumi/utils/recipe_text.dart';

void main() {
  const sample = MenuItem(
    id: 1,
    ageCategoryId: 3,
    ageCategory: '1–3 tahun',
    name: 'Nasi Beras Merah dengan Ayam dan Sayuran [USDA] (36-47 bulan)',
    type: 'utama',
    minAge: 36,
    maxAge: 47,
    description:
        'DRAFT USDA-ARROZ-25. Bahan untuk 25 porsi sumber; Foto referensi: https://example.org',
  );
  test('Judul tanpa kode dan usia ganda', () {
    expect(
      recipeTitle(sample.name),
      'Nasi Beras Merah dengan Ayam dan Sayuran',
    );
    expect(sample.ageLabel, '36–47 bulan');
    expect(recipeIntro(sample), isNot(contains('DRAFT')));
    expect(recipeIntro(sample), isNot(contains('https')));
    expect(recipeYield(sample.description, null), 25);
  });
  test('Takaran dan suhu tetap ada', () {
    const s =
        'Ringkasan prosedur sumber untuk 25 porsi (bukan instruksi porsi individu). Masak beras dengan air. Lumuri ayam menggunakan sebagian bumbu, panggang hingga matang sempurna (suhu internal 74°C).';
    expect(recipeYield(null, s), 25);
    final steps = recipeSteps(s);
    expect(steps.length, 2);
    expect(steps.last, contains('74°C'));
    expect(steps.first, 'Masak beras dengan air.');
  });
  test('Nomor urut tidak digandakan', () {
    expect(recipeSteps('1. Cuci beras.\n2. Tambahkan 1.5 liter air.'), [
      'Cuci beras.',
      'Tambahkan 1.5 liter air.',
    ]);
    expect(recipeSteps('1) Aduk. 2) Sajikan.'), ['Aduk.', 'Sajikan.']);
  });
  test('Resep lain tidak diasumsikan 25 porsi', () {
    expect(recipeYield(null, 'Masak.'), isNull);
    expect(recipeSteps(null), isEmpty);
    expect(recipeSteps('Cuci bahan. Kukus sampai lunak.'), [
      'Cuci bahan.',
      'Kukus sampai lunak.',
    ]);
  });
}
