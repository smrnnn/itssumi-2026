import 'package:flutter_test/flutter_test.dart';
import 'package:itssumi/utils/portion_akg.dart';

void main() {
  test('Persentase dari API tidak dikalikan lagi', () {
    expect(portionPercent(12.3), '12,3%');
    expect(portionBar(12.3), closeTo(.123, .00001));
  });
  test('Nilai kosong dibedakan dari nol', () {
    expect(portionPercent(null), '—');
    expect(portionBar(null), isNull);
    expect(portionPercent(0), '0%');
    expect(portionBar(0), 0);
  });
  test('Angka di atas 100 persen tetap utuh', () {
    expect(portionPercent(125), '125%');
    expect(portionBar(125), 1);
  });
  test('Nama kolom API sesuai label', () {
    expect(
      [
        'energi_kkal',
        'protein_g',
        'lemak_g',
        'karbohidrat_g',
        'serat_g',
      ].map(portionLabel).toList(),
      ['Energi', 'Protein', 'Lemak', 'Karbohidrat', 'Serat'],
    );
  });
}
