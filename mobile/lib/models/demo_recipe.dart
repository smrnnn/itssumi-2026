class DemoRecipe {
  final String name, mealTime, description, texture;
  final bool isMain;
  final int minAge, maxAge, minutes;
  final String? image;
  final List<String> ingredients, steps, allergenKeys;

  const DemoRecipe({
    required this.name,
    required this.mealTime,
    required this.description,
    required this.texture,
    required this.isMain,
    required this.minAge,
    required this.maxAge,
    required this.minutes,
    required this.ingredients,
    required this.steps,
    required this.allergenKeys,
    this.image,
  });

  String get ageLabel => '$minAge–$maxAge bulan';

  static DemoRecipe? find(String name) {
    for (final recipe in demoRecipes) {
      if (recipe.name == name) return recipe;
    }
    return null;
  }
}

const demoRecipes = <DemoRecipe>[
  DemoRecipe(
    name: 'Bubur Ayam Wortel',
    mealTime: 'Sarapan',
    description: 'Bubur beras dengan ayam matang dan wortel.',
    texture: 'Lumat atau lembut, sesuai kemampuan makan anak.',
    isMain: true, minAge: 6, maxAge: 11, minutes: 25,
    ingredients: ['Beras', 'Daging ayam tanpa tulang', 'Wortel', 'Air bersih'],
    allergenKeys: ['beras', 'ayam', 'wortel'],
    steps: [
      'Cuci beras dan wortel. Potong bahan kecil-kecil.',
      'Masak beras, ayam dan wortel dengan air hingga semuanya matang dan lunak.',
      'Haluskan atau lumatkan sesuai kemampuan makan anak. Pastikan tidak ada tulang.',
      'Dinginkan hingga suhu aman sebelum disajikan.',
    ],
  ),
  DemoRecipe(
    name: 'Puree Pisang Alpukat',
    mealTime: 'Camilan',
    description: 'Pisang dan alpukat matang yang dilumatkan.',
    texture: 'Lumat lembut sesuai kemampuan makan anak.',
    isMain: false, minAge: 6, maxAge: 11, minutes: 5,
    image: 'assets/logos/menu_puree_pisang_alpukat.jpg',
    ingredients: ['Pisang matang', 'Alpukat matang'],
    allergenKeys: ['pisang', 'alpukat'],
    steps: [
      'Cuci kulit buah sebelum dikupas.',
      'Ambil daging buah dan buang biji serta bagian yang keras.',
      'Lumatkan hingga tekstur sesuai kemampuan makan anak.',
      'Sajikan segera dalam porsi sesuai kebutuhan anak.',
    ],
  ),
  DemoRecipe(
    name: 'Nasi Tim Ayam Brokoli',
    mealTime: 'Makan siang',
    description: 'Nasi tim lembut dengan ayam, wortel dan brokoli.',
    texture: 'Nasi lunak, bahan dipotong kecil sesuai kemampuan anak.',
    isMain: true, minAge: 12, maxAge: 59, minutes: 30,
    image: 'assets/logos/menu_nasi_tim_ayam.jpg',
    ingredients: ['Beras', 'Daging ayam tanpa tulang', 'Wortel', 'Brokoli', 'Air bersih'],
    allergenKeys: ['beras', 'ayam', 'wortel', 'brokoli'],
    steps: [
      'Cuci beras dan sayuran. Potong ayam dan sayuran kecil-kecil.',
      'Masak beras dan ayam dengan air hingga ayam matang sempurna.',
      'Masukkan wortel dan brokoli, lanjutkan memasak hingga seluruh bahan lunak.',
      'Sesuaikan tekstur dan dinginkan sebelum disajikan.',
    ],
  ),
  DemoRecipe(
    name: 'Sup Ikan Kuah Bening',
    mealTime: 'Makan malam',
    description: 'Sup ikan dori dan labu siam dengan kuah bening.',
    texture: 'Ikan matang tanpa duri, sayuran lunak.',
    isMain: true, minAge: 12, maxAge: 59, minutes: 20,
    image: 'assets/logos/menu_sup_ikan.jpg',
    ingredients: ['Fillet ikan dori', 'Labu siam', 'Air bersih'],
    allergenKeys: ['ikan', 'labu siam'],
    steps: [
      'Cuci labu siam dan potong kecil-kecil.',
      'Periksa fillet dengan teliti dan singkirkan seluruh duri.',
      'Masak labu siam dan ikan dalam air hingga matang sempurna dan lunak.',
      'Periksa kembali duri, sesuaikan tekstur dan sajikan setelah cukup dingin.',
    ],
  ),
  DemoRecipe(
    name: 'Puding Susu Buah',
    mealTime: 'Camilan',
    description: 'Puding lunak dari susu sapi pasteurisasi dan pisang.',
    texture: 'Sangat lunak, bukan potongan kenyal atau besar.',
    isMain: false, minAge: 12, maxAge: 59, minutes: 20,
    ingredients: ['Susu sapi pasteurisasi', 'Agar-agar bubuk tawar', 'Pisang matang'],
    allergenKeys: ['susu sapi', 'agar', 'pisang'],
    steps: [
      'Periksa label bahan dan siapkan pisang matang yang dilumatkan.',
      'Masak susu dan sedikit agar sesuai petunjuk kemasan agar hasilnya lunak.',
      'Dinginkan, lalu lumatkan puding bersama pisang.',
      'Sajikan dalam jumlah kecil dengan pengawasan orang dewasa.',
    ],
  ),
  DemoRecipe(
    name: 'Potongan Pepaya Matang',
    mealTime: 'Camilan',
    description: 'Pepaya matang yang sudah dikupas dan dibuang bijinya.',
    texture: 'Lunak dan dipotong kecil sesuai kemampuan anak.',
    isMain: false, minAge: 12, maxAge: 59, minutes: 5,
    ingredients: ['Pepaya matang'],
    allergenKeys: ['pepaya'],
    steps: [
      'Cuci kulit pepaya sebelum dikupas.',
      'Buang kulit dan biji seluruhnya.',
      'Potong kecil atau lumatkan sesuai kemampuan makan anak.',
      'Sajikan segera dengan pengawasan orang dewasa.',
    ],
  ),
];

String normalizeAllergy(String value) => value
    .trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

// Kategori yang dikenali oleh katalog demo ini, bukan tes klinis alergi.
String? allergyKey(String raw) {
  final value = normalizeAllergy(raw);
  const aliases = <String, String>{
    'telur': 'telur', 'telur ayam': 'telur',
    'kacang tanah': 'kacang tanah', 'peanut': 'kacang tanah',
    'susu': 'susu sapi', 'susu sapi': 'susu sapi', 'dairy': 'susu sapi',
    'ikan': 'ikan', 'seafood': 'ikan', 'ikan/seafood': 'ikan',
    'ikan / seafood': 'ikan', 'ikan dori': 'ikan', 'dori': 'ikan',
    'udang': 'ikan', 'kerang': 'ikan', 'salmon': 'ikan',
    'gandum': 'gandum', 'terigu': 'gandum', 'gluten': 'gandum',
    'kedelai': 'kedelai', 'soy': 'kedelai',
    'ayam': 'ayam', 'daging ayam': 'ayam', 'beras': 'beras', 'nasi': 'beras',
    'wortel': 'wortel', 'brokoli': 'brokoli', 'pisang': 'pisang',
    'alpukat': 'alpukat', 'pepaya': 'pepaya', 'labu siam': 'labu siam',
    'agar': 'agar', 'agar-agar': 'agar',
  };
  return aliases[value];
}

bool isNoAllergy(String raw) => const [
  '', 'tidak ada', 'tidak ada alergi', 'none',
].contains(normalizeAllergy(raw));

int? recipeAgeMonths(String value) {
  final parts = value.trim().split('/');
  if (parts.length != 3) return null;
  final d = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final y = int.tryParse(parts[2]);
  if (d == null || m == null || y == null) return null;
  if (y < 1900 || m < 1 || m > 12 || d < 1 || d > 31) return null;
  final birth = DateTime(y, m, d);
  final now = DateTime.now();
  if (birth.year != y || birth.month != m || birth.day != d || birth.isAfter(now)) {
    return null;
  }
  return (now.year - y) * 12 + now.month - m - (now.day < d ? 1 : 0);
}
