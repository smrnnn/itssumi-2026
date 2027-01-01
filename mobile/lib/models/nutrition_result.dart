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

class AssessmentResult {
  final String status;
  final String label;
  final String summary;
  final String? note;
  final String measurementDate;
  final int ageMonths;
  const AssessmentResult._(
    this.status,
    this.label,
    this.summary,
    this.note,
    this.measurementDate,
    this.ageMonths,
  );

  factory AssessmentResult.fromApi(
    Map<String, dynamic> json, {
    required int expectedChildId,
    required int expectedRecordId,
  }) {
    if (_integer(json['child_id'], minimum: 1) != expectedChildId ||
        _integer(json['record_id'], minimum: 1) != expectedRecordId) {
      throw const FormatException('Hasil tidak sesuai dengan pengukuran.');
    }
    final status = _text(json['status']);
    final age = _integer(json['usia_bulan']);
    if (age > 59 ||
        !const {'sesuai_usia', 'perlu_perhatian'}.contains(status)) {
      throw const FormatException('Ringkasan tidak dikenali.');
    }
    return AssessmentResult._(
      status,
      _text(json['label']),
      _text(json['ringkasan']),
      json['catatan'] == null ? null : _text(json['catatan']),
      _date(json['tanggal_pengukuran']),
      age,
    );
  }
}
