String _text(dynamic value, {bool allowEmpty = false}) {
  if (value is! String || (!allowEmpty && value.trim().isEmpty)) {
    throw const FormatException('Format teks hasil gizi tidak valid.');
  }
  return value;
}

int _integer(dynamic value, {int minimum = 0}) {
  if (value is! int || value < minimum) {
    throw const FormatException('Format angka hasil gizi tidak valid.');
  }
  return value;
}

num _number(dynamic value, {bool nonNegative = false}) {
  if (value is! num || !value.isFinite || (nonNegative && value < 0)) {
    throw const FormatException('Nilai hasil gizi tidak valid.');
  }
  return value;
}

bool _flag(dynamic value) {
  if (value is! bool) {
    throw const FormatException('Format status hasil gizi tidak valid.');
  }
  return value;
}

String _date(dynamic value) {
  final text = _text(value);
  final parsed = DateTime.tryParse(text);
  if (parsed == null ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text) ||
      parsed.toIso8601String().substring(0, 10) != text) {
    throw const FormatException('Tanggal referensi tidak valid.');
  }
  return '${parsed.day}/${parsed.month}/${parsed.year}';
}

String displayNutritionNumber(num value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}

class AkgResult {
  final int childId;
  final int ageMonths;
  final String referenceDate;
  final String category;
  final num energy;
  final num protein;
  final num fat;
  final num carbohydrate;
  final num fiber;
  final num water;
  final String source;
  final String note;

  const AkgResult({
    required this.childId,
    required this.ageMonths,
    required this.referenceDate,
    required this.category,
    required this.energy,
    required this.protein,
    required this.fat,
    required this.carbohydrate,
    required this.fiber,
    required this.water,
    required this.source,
    required this.note,
  });

  factory AkgResult.fromApi(
    Map<String, dynamic> json, {
    required int expectedChildId,
  }) {
    final id = _integer(json['child_id'], minimum: 1);
    if (id != expectedChildId) {
      throw const FormatException('Referensi AKG bukan milik anak ini.');
    }

    return AkgResult(
      childId: id,
      ageMonths: _integer(json['usia_bulan']),
      referenceDate: _date(json['tanggal_acuan']),
      category: _text(json['kategori_usia_nama']),
      energy: _number(json['energi_kkal'], nonNegative: true),
      protein: _number(json['protein_g'], nonNegative: true),
      fat: _number(json['lemak_g'], nonNegative: true),
      carbohydrate: _number(json['karbohidrat_g'], nonNegative: true),
      fiber: _number(json['serat_g'], nonNegative: true),
      water: _number(json['air_ml'], nonNegative: true),
      source: _text(json['sumber']),
      note: _text(json['catatan'], allowEmpty: true),
    );
  }
}

class ZScoreIndex {
  final String index;
  final num? zScore;
  final String? status;
  final bool needsVerification;
  final String? note;

  const ZScoreIndex({
    required this.index,
    required this.zScore,
    required this.status,
    required this.needsVerification,
    required this.note,
  });

  factory ZScoreIndex.fromApi(Map<String, dynamic> json) {
    return ZScoreIndex(
      index: _text(json['indeks']),
      zScore: json['z_score'] == null ? null : _number(json['z_score']),
      status: json['status'] == null ? null : _text(json['status']),
      needsVerification: _flag(json['perlu_verifikasi']),
      note: json['catatan'] == null
          ? null
          : _text(json['catatan'], allowEmpty: true),
    );
  }

  String get label =>
      const <String, String>{
        'BB_U': 'BB/U',
        'PB_U': 'PB/U',
        'TB_U': 'TB/U',
        'BB_PB': 'BB/PB',
        'BB_TB': 'BB/TB',
        'IMT_U': 'IMT/U',
      }[index] ??
      index;

  bool get incomplete => zScore == null || status == null;
}

class AssessmentResult {
  final int childId;
  final int recordId;
  final String measurementDate;
  final int ageMonths;
  final List<ZScoreIndex> indices;
  final bool needsVerification;
  final String method;
  final String note;

  const AssessmentResult({
    required this.childId,
    required this.recordId,
    required this.measurementDate,
    required this.ageMonths,
    required this.indices,
    required this.needsVerification,
    required this.method,
    required this.note,
  });

  factory AssessmentResult.fromApi(
    Map<String, dynamic> json, {
    required int expectedChildId,
    required int expectedRecordId,
  }) {
    final childId = _integer(json['child_id'], minimum: 1);
    final recordId = _integer(json['record_id'], minimum: 1);
    if (childId != expectedChildId || recordId != expectedRecordId) {
      throw const FormatException('Hasil bukan untuk pengukuran ini.');
    }

    final raw = json['hasil'];
    if (raw is! List) {
      throw const FormatException('Daftar indeks tidak valid.');
    }
    final indices = raw.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Indeks hasil tidak valid.');
      }
      return ZScoreIndex.fromApi(item);
    }).toList();

    if (indices.map((item) => item.index).toSet().length != indices.length) {
      throw const FormatException('Indeks hasil terduplikasi.');
    }

    return AssessmentResult(
      childId: childId,
      recordId: recordId,
      measurementDate: _date(json['tanggal_pengukuran']),
      ageMonths: _integer(json['usia_bulan']),
      indices: indices,
      needsVerification: _flag(json['perlu_verifikasi']),
      method: _text(json['metode']),
      note: _text(json['catatan'], allowEmpty: true),
    );
  }

  bool get showVerification =>
      needsVerification ||
      indices.length != 4 ||
      indices.any((item) => item.needsVerification || item.incomplete);
}
