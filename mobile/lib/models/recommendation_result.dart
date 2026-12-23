class RecommendationAnswers {
  final bool allergyConfirmed;
  final bool otherKnownAllergy;
  final bool clinicalConcern;
  final bool feedingReady;
  final List<int> allergenIds;

  RecommendationAnswers({
    required this.allergyConfirmed,
    required this.otherKnownAllergy,
    required this.clinicalConcern,
    required this.feedingReady,
    required List<int> allergenIds,
  }) : allergenIds = List.unmodifiable(allergenIds);

  Map<String, dynamic> toJson() => {
    'allergy_confirmed': allergyConfirmed,
    'other_known_allergy': otherKnownAllergy,
    'clinical_concern': clinicalConcern,
    'feeding_ready': feedingReady,
    'alergen_ids': allergenIds,
  };
}

String _requiredText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Kolom $key tidak valid.');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Kolom $key tidak valid.');
  return value;
}

double _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num || !value.isFinite || value < 0) {
    throw FormatException('Kolom $key tidak valid.');
  }
  return value.toDouble();
}

class RecommendedMenu {
  final int id;
  final String name;
  final String type;
  final String texture;
  final String? photoPath;
  final double portionGrams;
  final double energy;
  final double protein;
  final double fat;
  final double carbohydrate;
  final double fiber;
  final String nutritionSource;
  final List<int> allergenIds;
  final Map<String, double?> contributions;

  const RecommendedMenu({
    required this.id,
    required this.name,
    required this.type,
    required this.texture,
    this.photoPath,
    required this.portionGrams,
    required this.energy,
    required this.protein,
    required this.fat,
    required this.carbohydrate,
    required this.fiber,
    required this.nutritionSource,
    required this.allergenIds,
    required this.contributions,
  });

  factory RecommendedMenu.fromJson(Map<String, dynamic> json) {
    final id = _requiredInt(json, 'id');
    final type = _requiredText(json, 'jenis_menu');
    if (id <= 0 || (type != 'utama' && type != 'selingan')) {
      throw const FormatException('Identitas menu tidak valid.');
    }
    final rawAllergens = json['alergen_ids'];
    if (rawAllergens is! List ||
        rawAllergens.any((item) => item is! int || item <= 0)) {
      throw const FormatException('Informasi alergen tidak valid.');
    }
    final rawContributions = json['kontribusi_akg_persen'];
    if (rawContributions is! Map<String, dynamic>) {
      throw const FormatException('Kontribusi AKG tidak valid.');
    }
    final contributions = <String, double?>{};
    for (final entry in rawContributions.entries) {
      final value = entry.value;
      if (value != null && (value is! num || !value.isFinite || value < 0)) {
        throw const FormatException('Kontribusi AKG tidak valid.');
      }
      contributions[entry.key] = value == null
          ? null
          : (value as num).toDouble();
    }
    final photoPath = json['foto_path'];
    if (photoPath != null && photoPath is! String) {
      throw const FormatException('Path foto tidak valid.');
    }
    return RecommendedMenu(
      id: id,
      name: _requiredText(json, 'nama'),
      type: type,
      texture: _requiredText(json, 'tekstur'),
      photoPath: photoPath as String?,
      portionGrams: _requiredNumber(json, 'porsi_gram'),
      energy: _requiredNumber(json, 'energi_kkal'),
      protein: _requiredNumber(json, 'protein_g'),
      fat: _requiredNumber(json, 'lemak_g'),
      carbohydrate: _requiredNumber(json, 'karbohidrat_g'),
      fiber: _requiredNumber(json, 'serat_g'),
      nutritionSource: _requiredText(json, 'sumber_gizi'),
      allergenIds: List<int>.unmodifiable(rawAllergens.cast<int>()),
      contributions: Map<String, double?>.unmodifiable(contributions),
    );
  }
}

class RecommendationResult {
  final int childId;
  final int ageMonths;
  final String status;
  final String reason;
  final List<RecommendedMenu> menus;
  final String note;

  const RecommendationResult({
    required this.childId,
    required this.ageMonths,
    required this.status,
    required this.reason,
    required this.menus,
    required this.note,
  });

  bool get hasCandidates => status == 'berhasil' && menus.isNotEmpty;

  factory RecommendationResult.fromJson(Map<String, dynamic> json) {
    final childId = _requiredInt(json, 'child_id');
    final age = _requiredInt(json, 'usia_bulan');
    if (childId <= 0 || age < 0 || age > 59) {
      throw const FormatException('Identitas atau usia anak tidak valid.');
    }
    final status = _requiredText(json, 'status');
    final rawMenus = json['menus'];
    if (rawMenus is! List) {
      throw const FormatException('Daftar menu tidak valid.');
    }
    final menus = rawMenus
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Isi rekomendasi tidak valid.');
          }
          return RecommendedMenu.fromJson(item);
        })
        .toList(growable: false);
    if ((status == 'berhasil' && (menus.isEmpty || age < 6)) ||
        (status != 'berhasil' && menus.isNotEmpty)) {
      throw const FormatException('Status dan daftar kandidat tidak sesuai.');
    }
    return RecommendationResult(
      childId: childId,
      ageMonths: age,
      status: status,
      reason: _requiredText(json, 'alasan'),
      menus: List.unmodifiable(menus),
      note: _requiredText(json, 'catatan'),
    );
  }
}
