String _requiredText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Kolom $key tidak valid.');
  }
  return value;
}

String? _optionalText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) throw FormatException('Kolom $key tidak valid.');
  return value.trim().isEmpty ? null : value;
}

int? _optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! int) throw FormatException('Kolom $key tidak valid.');
  return value;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = _optionalInt(json, key);
  if (value == null) throw FormatException('Kolom $key tidak tersedia.');
  return value;
}

double? _optionalNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! num || !value.isFinite) {
    throw FormatException('Kolom $key tidak valid.');
  }
  return value.toDouble();
}

List<T> _readList<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Map<String, dynamic>) parse,
) {
  final value = json[key];
  if (value is! List) throw FormatException('Kolom $key tidak valid.');
  return value
      .map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw FormatException('Isi $key tidak valid.');
        }
        return parse(entry);
      })
      .toList(growable: false);
}

String formatMenuNumber(double? value) {
  if (value == null) return '—';
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '')
      .replaceAll('.', ',');
}

class MenuItem {
  final int id;
  final int ageCategoryId;
  final String ageCategory;
  final String name;
  final String type;
  final String? description;
  final String? photoPath;
  final String? texture;
  final int? minutes;
  final String? mealTime;
  final int? minAge;
  final int? maxAge;
  final double? portionGrams;
  final double? energy;
  final double? protein;
  final double? fat;
  final double? carbohydrate;
  final double? fiber;
  final String? nutritionSource;

  const MenuItem({
    required this.id,
    required this.ageCategoryId,
    required this.ageCategory,
    required this.name,
    required this.type,
    this.description,
    this.photoPath,
    this.texture,
    this.minutes,
    this.mealTime,
    this.minAge,
    this.maxAge,
    this.portionGrams,
    this.energy,
    this.protein,
    this.fat,
    this.carbohydrate,
    this.fiber,
    this.nutritionSource,
  });

  bool get isMain => type == 'utama';

  String get ageLabel {
    if (minAge != null && maxAge != null) {
      return '$minAge–$maxAge bulan';
    }
    return ageCategory;
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final type = _requiredText(json, 'jenis_menu');
    if (type != 'utama' && type != 'selingan') {
      throw const FormatException('Jenis menu tidak valid.');
    }
    final id = _requiredInt(json, 'id');
    if (id <= 0) throw const FormatException('ID menu tidak valid.');
    return MenuItem(
      id: id,
      ageCategoryId: _requiredInt(json, 'kategori_usia_id'),
      ageCategory: _requiredText(json, 'kategori_usia_nama'),
      name: _requiredText(json, 'nama'),
      type: type,
      description: _optionalText(json, 'deskripsi'),
      photoPath: _optionalText(json, 'foto_path'),
      texture: _optionalText(json, 'tekstur'),
      minutes: _optionalInt(json, 'durasi_menit'),
      mealTime: _optionalText(json, 'waktu_makan'),
      minAge: _optionalInt(json, 'usia_min_bulan'),
      maxAge: _optionalInt(json, 'usia_max_bulan'),
      portionGrams: _optionalNumber(json, 'porsi_gram'),
      energy: _optionalNumber(json, 'energi_kkal'),
      protein: _optionalNumber(json, 'protein_g'),
      fat: _optionalNumber(json, 'lemak_g'),
      carbohydrate: _optionalNumber(json, 'karbohidrat_g'),
      fiber: _optionalNumber(json, 'serat_g'),
      nutritionSource: _optionalText(json, 'sumber_gizi'),
    );
  }
}

class MenuIngredient {
  final int id;
  final String name;
  final double? quantity;
  final String? unit;
  final int order;

  const MenuIngredient({
    required this.id,
    required this.name,
    this.quantity,
    this.unit,
    required this.order,
  });

  factory MenuIngredient.fromJson(Map<String, dynamic> json) {
    return MenuIngredient(
      id: _requiredInt(json, 'id'),
      name: _requiredText(json, 'nama_bahan'),
      quantity: _optionalNumber(json, 'jumlah'),
      unit: _optionalText(json, 'satuan'),
      order: _requiredInt(json, 'urutan'),
    );
  }

  String get label {
    final amount = quantity == null ? null : formatMenuNumber(quantity);
    final measurement = [
      ?amount,
      ?unit,
    ].join(' ');
    return measurement.isEmpty ? name : '$name — $measurement';
  }
}

class MenuAllergen {
  final int id;
  final String name;
  final String? description;

  const MenuAllergen({required this.id, required this.name, this.description});

  factory MenuAllergen.fromJson(Map<String, dynamic> json) => MenuAllergen(
    id: _requiredInt(json, 'id'),
    name: _requiredText(json, 'nama'),
    description: _optionalText(json, 'keterangan'),
  );
}

class MenuDetail {
  final MenuItem menu;
  final String? instructions;
  final List<MenuIngredient> ingredients;
  final List<MenuAllergen> allergens;

  const MenuDetail({
    required this.menu,
    this.instructions,
    required this.ingredients,
    required this.allergens,
  });

  factory MenuDetail.fromJson(Map<String, dynamic> json) => MenuDetail(
    menu: MenuItem.fromJson(json),
    instructions: _optionalText(json, 'cara_membuat'),
    ingredients: _readList(json, 'bahan', MenuIngredient.fromJson),
    allergens: _readList(json, 'alergen', MenuAllergen.fromJson),
  );
}
