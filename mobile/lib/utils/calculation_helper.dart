class CalculationHelper {
  // Fungsi untuk membaca berbagai format tanggal
  static DateTime? _parseDate(String dateStr) {
    try {
      if (dateStr.contains('/')) {
        // Format dd/MM/yyyy
        List<String> parts = dateStr.split('/');
        return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      } else if (dateStr.contains(' ')) {
        // Format dd Month yyyy
        List<String> parts = dateStr.split(' ');
        return DateTime(int.parse(parts[2]), _getMonthNumber(parts[1]), int.parse(parts[0]));
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static String calculateAge(String birthDateStr) {
    DateTime? birthDate = _parseDate(birthDateStr);
    if (birthDate == null) return "0 Tahun 0 Bulan";

    DateTime now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;

    if (now.day < birthDate.day) {
      months--;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    if (years <= 0 && months <= 0) return "Baru Lahir";
    if (years == 0) return "$months Bulan";
    if (months == 0) return "$years Tahun";
    return "$years Tahun $months Bulan";
  }

  static Map<String, String> calculateAKG(String birthDateStr) {
    DateTime? birthDate = _parseDate(birthDateStr);
    if (birthDate == null) {
      return {"energi": "-", "protein": "-", "lemak": "-", "karbo": "-", "serat": "-", "air": "-"};
    }

    DateTime now = DateTime.now();
    int totalMonths = (now.year - birthDate.year) * 12 + (now.month - birthDate.month);

    if (totalMonths <= 5) {
      return {"energi": "550", "protein": "9", "lemak": "31", "karbo": "59", "serat": "0", "air": "700"};
    } else if (totalMonths <= 11) {
      return {"energi": "800", "protein": "15", "lemak": "35", "karbo": "105", "serat": "11", "air": "900"};
    } else if (totalMonths <= 36) {
      return {"energi": "1350", "protein": "20", "lemak": "45", "karbo": "215", "serat": "19", "air": "1150"};
    } else if (totalMonths <= 72) {
      return {"energi": "1400", "protein": "25", "lemak": "50", "karbo": "220", "serat": "20", "air": "1450"};
    } else {
      return {"energi": "-", "protein": "-", "lemak": "-", "karbo": "-", "serat": "-", "air": "-"};
    }
  }

  static int _getMonthNumber(String monthName) {
    const months = {
      'Januari': 1, 'Februari': 2, 'Maret': 3, 'April': 4, 'Mei': 5, 'Juni': 6,
      'Juli': 7, 'Agustus': 8, 'September': 9, 'Oktober': 10, 'November': 11, 'Desember': 12
    };
    return months[monthName] ?? 1;
  }
}