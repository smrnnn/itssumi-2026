// ==========================================
// HELPER DATA API
// ==========================================

int _readId(dynamic value) {
  if (value is! int || value <= 0) {
    throw const FormatException('ID data tidak valid.');
  }

  return value;
}

String _readString(dynamic value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Data teks tidak valid.');
  }

  return value;
}

double _readMeasurement(dynamic value) {
  if (value is! num || !value.isFinite || value <= 0) {
    throw const FormatException('Data pengukuran tidak valid.');
  }

  return value.toDouble();
}

DateTime _readApiDate(dynamic value) {
  final text = _readString(value);
  final date = DateTime.tryParse(text);

  if (date == null ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text) ||
      date.toIso8601String().substring(0, 10) != text) {
    throw const FormatException('Format tanggal tidak valid.');
  }

  return date;
}

String _displayDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

// ==========================================
// MODEL RIWAYAT PERTUMBUHAN
// ==========================================

class GrowthRecord {
  final int? id;
  final int? childId;

  final String date;
  final double weight;
  final double height;

  final String? position;
  final String note;
  final List<String> conditions;
  final String facility;

  final double? headCircumference;
  final double? upperArmCircumference;

  GrowthRecord({
    this.id,
    this.childId,
    required this.date,
    required this.weight,
    required this.height,
    this.position,
    this.note = '',
    this.conditions = const [],
    this.facility = '',
    this.headCircumference,
    this.upperArmCircumference,
  });

  // Format penyimpanan sebelumnya.
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (childId != null) 'childId': childId,
    'date': date,
    'weight': weight,
    'height': height,
    if (position != null) 'position': position,
    'note': note,
    'conditions': conditions,
    'facility': facility,
    if (headCircumference != null) 'headCircumference': headCircumference,
    if (upperArmCircumference != null)
      'upperArmCircumference': upperArmCircumference,
  };

  // Membaca format penyimpanan lokal sebelumnya.
  factory GrowthRecord.fromJson(Map<String, dynamic> json) => GrowthRecord(
    id: json['id'] as int?,
    childId: json['childId'] as int?,
    date: json['date'],
    weight: (json['weight'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    position: json['position'] as String?,
    note: json['note']?.toString() ?? '',
    conditions:
        (json['conditions'] as List?)?.map((e) => e.toString()).toList() ??
        <String>[],
    facility: json['facility']?.toString() ?? '',
    headCircumference: (json['headCircumference'] as num?)?.toDouble(),
    upperArmCircumference: (json['upperArmCircumference'] as num?)?.toDouble(),
  );

  // Membaca data riwayat pertumbuhan dari FastAPI.
  factory GrowthRecord.fromApi(Map<String, dynamic> json) {
    final position = json['posisi_pengukuran'];

    if (position != null && position != 'terlentang' && position != 'berdiri') {
      throw const FormatException('Posisi pengukuran tidak valid.');
    }

    return GrowthRecord(
      id: _readId(json['id']),
      childId: _readId(json['child_id']),
      date: _displayDate(_readApiDate(json['tanggal_pengukuran'])),
      weight: _readMeasurement(json['berat_badan']),
      height: _readMeasurement(json['tinggi_badan']),
      position: position as String?,
      note: json['catatan_bunda'] as String? ?? '',
      conditions: List<String>.from(json['kondisi_anak'] as List),
      facility: json['tempat_pengukuran'] as String? ?? '',
    );
  }
}

// ==========================================
// MODEL PROFIL ANAK
// ==========================================

class ChildProfile {
  final int? id;

  final String name;
  final String birthDate;
  final String gender;

  final String weight;
  final String height;

  final List<String> allergies;
  final List<int> allergenIds;

  final String lastUpdated;
  final List<GrowthRecord> history;

  ChildProfile({
    this.id,
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.weight,
    required this.height,
    required this.allergies,
    this.allergenIds = const [],
    required this.lastUpdated,
    required this.history,
  });

  // Memeriksa apakah pengukuran sudah tersedia.
  bool get hasMeasurement => history.isNotEmpty;

  // Mengambil pengukuran terbaru dari data API.
  GrowthRecord? get latestRecord {
    return history.isEmpty ? null : history.last;
  }

  // Format penyimpanan sebelumnya.
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'birthDate': birthDate,
    'gender': gender,
    'weight': weight,
    'height': height,
    'allergies': allergies,
    'allergenIds': allergenIds,
    'lastUpdated': lastUpdated,
    'history': history.map((x) => x.toJson()).toList(),
  };

  // Tetap kompatibel dengan model lama.
  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
    id: json['id'] as int?,
    name: json['name'],
    birthDate: json['birthDate'],
    gender: json['gender'],
    weight: json['weight'],
    height: json['height'],
    allergies: List<String>.from(json['allergies']),
    allergenIds: List<int>.from(json['allergenIds'] as List? ?? []),
    lastUpdated: json['lastUpdated'] ?? '-',
    history: json['history'] != null
        ? (json['history'] as List)
              .map((i) => GrowthRecord.fromJson(i))
              .toList()
        : [],
  );

  // Membaca profil anak, alergi, dan pertumbuhan
  // dari hasil permintaan FastAPI.
  factory ChildProfile.fromApi({
    required Map<String, dynamic> child,
    required List<Map<String, dynamic>> allergies,
    required List<Map<String, dynamic>> growthRecords,
  }) {
    final childId = _readId(child['id']);

    // Mengurutkan data dari tanggal terlama ke terbaru.
    final sortedRecords = [...growthRecords]
      ..sort((a, b) {
        final dateA = _readApiDate(a['tanggal_pengukuran']);

        final dateB = _readApiDate(b['tanggal_pengukuran']);

        final dateComparison = dateA.compareTo(dateB);

        if (dateComparison != 0) {
          return dateComparison;
        }

        return _readId(a['id']).compareTo(_readId(b['id']));
      });

    final history = sortedRecords.map(GrowthRecord.fromApi).toList();

    // Memastikan seluruh pengukuran milik anak ini.
    if (history.any((record) => record.childId != childId)) {
      throw const FormatException(
        'Kepemilikan riwayat pertumbuhan tidak sesuai.',
      );
    }

    final latest = history.isEmpty ? null : history.last;

    final String gender;

    switch (child['jenis_kelamin']) {
      case 'L':
        gender = 'Laki-laki';
        break;

      case 'P':
        gender = 'Perempuan';
        break;

      default:
        throw const FormatException('Jenis kelamin tidak valid.');
    }

    return ChildProfile(
      id: childId,
      name: _readString(child['nama']),
      birthDate: _displayDate(_readApiDate(child['tanggal_lahir'])),
      gender: gender,
      weight: latest?.weight.toString() ?? '',
      height: latest?.height.toString() ?? '',
      allergies: allergies.map((item) => _readString(item['nama'])).toList(),
      allergenIds: allergies.map((item) => _readId(item['id'])).toList(),
      lastUpdated: latest?.date ?? '-',
      history: history,
    );
  }
}
