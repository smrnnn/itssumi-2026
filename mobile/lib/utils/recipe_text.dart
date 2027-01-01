import '../models/menu_item.dart';

String recipeTitle(String name) {
  final clean = name
      .replaceFirst(
        RegExp(
          r'\s*(?:\[USDA\]\s*)?\(\d+\s*[-–]\s*\d+ bulan\)\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .replaceFirst(RegExp(r'\s*\[USDA\]\s*$', caseSensitive: false), '')
      .trim();
  return clean.isEmpty ? name : clean;
}

String recipeIntro(MenuItem menu) {
  final raw = menu.description?.trim() ?? '';
  final main = raw.split('Foto referensi:').first.trim();
  if (main.isNotEmpty &&
      !main.toUpperCase().startsWith('DRAFT') &&
      !main.contains('https://')) {
    final sentence = main.split(RegExp(r'(?<=[.!?])\s+|\n')).first;
    if (sentence.length <= 125) {
      return sentence;
    }
  }
  return switch (recipeTitle(menu.name)) {
    'Nasi Beras Merah dengan Ayam dan Sayuran' =>
      'Nasi merah berbumbu dengan ayam panggang, paprika, dan tomat.',
    'Nasi Kacang Tunggak dan Sayuran' =>
      'Nasi panggang dengan kacang tunggak, paprika, dan seledri.',
    'Roti Mini Isi Salad Telur' =>
      'Roti isi telur cincang, seledri, dan mayones.',
    'Panekuk Panggang dengan Pir Berbumbu' =>
      'Panekuk gandum panggang dengan saus pir dan rempah.',
    _ =>
      '${[menu.isMain ? 'Menu utama' : 'Menu selingan', if (menu.texture != null) 'bertekstur ${menu.texture}'].join(' ')}.',
  };
}

final _preface = RegExp(
  r'^Ringkasan prosedur sumber untuk (\d+) porsi \(bukan instruksi porsi individu\)\.\s*',
  caseSensitive: false,
);

int? recipeYield(String? description, String? instructions) {
  final match =
      _preface.firstMatch(instructions?.trim() ?? '') ??
      RegExp(
        r'\bBahan untuk (\d+) porsi\b',
        caseSensitive: false,
      ).firstMatch(description ?? '');
  return match == null ? null : int.tryParse(match.group(1)!);
}

List<String> recipeSteps(String? raw) {
  final body = (raw ?? '').trim().replaceFirst(_preface, '');
  if (body.isEmpty) {
    return const [];
  }
  final out = <String>[];
  final marker = RegExp(
    r'^\s*(?:(?:Langkah\s+)?\d+[.):]\s+|[-•]\s+)',
    caseSensitive: false,
  );
  final lines = body
      .replaceAll(RegExp(r'\s+(?=(?:Langkah\s+)?\d+[.)]\s+[A-Z])'), '\n')
      .split(RegExp(r'[\r\n]+'));
  for (final line in lines) {
    final trimmed = line.replaceFirst(marker, '').trim();
    if (trimmed.isEmpty) {
      continue;
    }
    final parts = marker.hasMatch(line)
        ? [trimmed]
        : trimmed.split(RegExp(r'(?<=[.!?])\s+(?=[A-Z])'));
    for (final part in parts) {
      out.add(switch (part) {
        'Lumuri ayam menggunakan sebagian bumbu, panggang hingga matang sempurna (suhu internal 74°C).' => 'Lumuri ayam dengan sebagian bumbu. Panggang hingga suhu bagian dalam ayam mencapai 74°C.',
        'Tumis bawang dan paprika; masukkan bumbu, tomat dan kaldu, lalu campurkan nasi matang.' => 'Tumis bawang dan paprika. Masukkan bumbu, tomat, dan kaldu, lalu aduk bersama nasi.',
        'Bagi ayam dan campuran nasi menjadi 25 bagian sesuai prosedur sumber.' =>
          'Bagi nasi dan ayam menjadi 25 porsi.',
        'Tambahkan air serta garam sumber dan didihkan.' =>
          'Tambahkan air dan garam, lalu didihkan.',
        'Tuangkan ke beras di wadah panggang tertutup; masak dengan oven sekitar 191°C sampai beras dan kacang matang lunak.' => 'Tuang ke dalam wadah berisi beras. Tutup dan panggang pada sekitar 191°C hingga nasi dan kacang lunak.',
        'Angkat daun laurel sebelum peninjauan penyajian.' =>
          'Angkat daun laurel sebelum disajikan.',
        'Bagi menurut hasil resep sumber.' => 'Bagi menjadi 25 porsi.',
        'Pertahankan penyimpanan dingin menurut prosedur sumber (maksimum sekitar 4°C).' =>
          'Simpan dalam lemari pendingin pada suhu maksimal 4°C.',
        'Potong panekuk menjadi 25 bagian; padankan dengan pir menurut ukuran sajian sumber.' => 'Potong panekuk menjadi 25 bagian. Sajikan setiap potong dengan ½ cup pir berbumbu.',
        _ => part,
      });
    }
  }
  return out;
}
