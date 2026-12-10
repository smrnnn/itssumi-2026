class GrowthRecord {
  final String date;
  final double weight;
  final double height;
  final String note;
  final List<String> conditions;
  final String facility;
  final double? headCircumference;
  final double? upperArmCircumference;

  GrowthRecord({
    required this.date,
    required this.weight,
    required this.height,
    this.note = '',
    this.conditions = const [],
    this.facility = '',
    this.headCircumference,
    this.upperArmCircumference,
  });

  Map<String, dynamic> toJson() => {
    'date': date, 'weight': weight, 'height': height,
    'note': note, 'conditions': conditions, 'facility': facility,
    if (headCircumference != null) 'headCircumference': headCircumference,
    if (upperArmCircumference != null) 'upperArmCircumference': upperArmCircumference,
  };

  factory GrowthRecord.fromJson(Map<String, dynamic> json) => GrowthRecord(
    date: json['date'],
    weight: (json['weight'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    note: json['note']?.toString() ?? '',
    conditions: (json['conditions'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
    facility: json['facility']?.toString() ?? '',
    headCircumference: (json['headCircumference'] as num?)?.toDouble(),
    upperArmCircumference: (json['upperArmCircumference'] as num?)?.toDouble(),
  );
}

class ChildProfile {
  final String name;
  final String birthDate;
  final String gender;
  final String weight;
  final String height;
  final List<String> allergies;
  final String lastUpdated;
  final List<GrowthRecord> history;

  ChildProfile({
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.weight,
    required this.height,
    required this.allergies,
    required this.lastUpdated,
    required this.history,
  });

  // Fungsi untuk mengubah data ke format JSON (saat disimpan)
  Map<String, dynamic> toJson() => {
    'name': name,
    'birthDate': birthDate,
    'gender': gender,
    'weight': weight,
    'height': height,
    'allergies': allergies,
    'lastUpdated': lastUpdated,
    'history': history.map((x) => x.toJson()).toList(),
  };

  // Fungsi untuk membaca data dari JSON (saat aplikasi dibuka)
  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
    name: json['name'],
    birthDate: json['birthDate'],
    gender: json['gender'],
    weight: json['weight'],
    height: json['height'],
    allergies: List<String>.from(json['allergies']),
    lastUpdated: json['lastUpdated'] ?? '-',
    history: json['history'] != null
        ? (json['history'] as List).map((i) => GrowthRecord.fromJson(i)).toList()
        : [],
  );
}
