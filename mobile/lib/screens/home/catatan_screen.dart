import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_assessment_notice.dart';
import '../toddler/update_growth_screen.dart';

class CatatanScreen extends StatefulWidget {
  final bool hasData;
  final ChildProfile? childData;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;

  const CatatanScreen({
    super.key,
    required this.hasData,
    this.childData,
    required this.onAddData,
    required this.onDataUpdated,
  });

  @override
  State<CatatanScreen> createState() => _CatatanScreenState();
}

class _CatatanScreenState extends State<CatatanScreen> {
  bool _showWeight = true;
  bool _openingForm = false;

  Future<void> _openGrowthForm() async {
    if (_openingForm) {
      return;
    }
    setState(() => _openingForm = true);
    try {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(builder: (_) => const UpdateGrowthScreen()),
      );
      if (!mounted) {
        return;
      }
      if (result == true) {
        widget.onDataUpdated();
      }
    } finally {
      if (mounted) {
        setState(() => _openingForm = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      child: !widget.hasData || child == null
          ? _emptyState()
          : _withData(child),
    );
  }

  Widget _heading() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Catatan tumbuh kembang', style: AppTheme.headlineLgMobile),
      const SizedBox(height: 6),
      Text(
        'Jurnal & riwayat kesehatan anak.',
        style: AppTheme.bodyMd.copyWith(color: AppTheme.onSurfaceVariant),
      ),
      const SizedBox(height: 20),
    ],
  );

  Widget _emptyState() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading(),
      _card(
        Column(
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: AppTheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                size: 40,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum ada catatan aktif',
              style: AppTheme.headlineMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Tambahkan profil balita terlebih dahulu untuk mulai mencatat pengukuran dan kondisi si kecil.',
              style: AppTheme.bodyMd.copyWith(color: AppTheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _button('Tambah profil balita', widget.onAddData),
          ],
        ),
      ),
    ],
  );

  Widget _withData(ChildProfile child) {
    // Tanggal yang sama mempertahankan urutan input.
    final indexed = child.history.asMap().entries.toList()
      ..sort((a, b) {
        final compare = _recordDate(a.value.date)
            .compareTo(_recordDate(b.value.date));
        return compare == 0 ? a.key.compareTo(b.key) : compare;
      });
    final records = indexed.map((entry) => entry.value).toList();
    final valid = records
        .where(
          (record) =>
              _recordDate(record.date).year != 1900 &&
              record.weight.isFinite &&
              record.weight > 0 &&
              record.height.isFinite &&
              record.height > 0,
        )
        .toList();
    final recent = valid.length > 6 ? valid.sublist(valid.length - 6) : valid;
    final journals = records.reversed
        .where(
          (record) =>
              record.note.trim().isNotEmpty || record.conditions.isNotEmpty,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.child_care_rounded,
                      color: AppTheme.primary,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.name, style: AppTheme.headlineMd),
                        const SizedBox(height: 5),
                        Text(
                          '${CalculationHelper.calculateAge(child.birthDate)} • ${child.gender}',
                          style: AppTheme.bodySm,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.tertiaryFixed,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Lihat penilaian per indeks',
                            style: AppTheme.labelMd.copyWith(
                              color: AppTheme.onTertiaryFixed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _metrics([
                _metric(
                  'Berat badan terakhir',
                  _measurement(
                    double.tryParse(child.weight.replaceAll(',', '.')),
                    'kg',
                  ),
                ),
                _metric(
                  'Tinggi badan terakhir',
                  _measurement(
                    double.tryParse(child.height.replaceAll(',', '.')),
                    'cm',
                  ),
                  cyan: true,
                ),
              ]),
              const SizedBox(height: 12),
              Text(
                'Pengukuran terakhir: ${child.lastUpdated}',
                style: AppTheme.bodySm,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GrowthAssessmentNotice(child: child),
        const SizedBox(height: 16),
        _button('Catat tumbuh kembang', _openingForm ? null : _openGrowthForm),
        const SizedBox(height: 16),
        _chart(recent, valid.length),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.history, 'Riwayat pengukuran'),
              const SizedBox(height: 6),
              Text('Diurutkan dari tanggal terbaru.', style: AppTheme.bodySm),
              const SizedBox(height: 12),
              if (records.isEmpty)
                Text(
                  'Belum ada riwayat pengukuran yang tersimpan.',
                  style: AppTheme.bodyMd,
                )
              else
                ...records.reversed.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _historyCard(record),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.edit_note_rounded, 'Jurnal & catatan khusus'),
              const SizedBox(height: 6),
              Text(
                'Kondisi dan catatan yang diisi saat pengukuran.',
                style: AppTheme.bodySm,
              ),
              const SizedBox(height: 12),
              if (journals.isEmpty)
                Text(
                  'Belum ada kondisi atau catatan khusus yang tersimpan.',
                  style: AppTheme.bodyMd,
                )
              else
                ...journals.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _journalCard(record),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.restaurant_menu, 'Gizi & porsi harian'),
              const SizedBox(height: 8),
              Text(
                'Pencatatan asupan makanan harian belum tersedia. Target AKG dapat dilihat di Profil.',
                style: AppTheme.bodySm,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.lightbulb_outline, 'Saran pertumbuhan anak'),
              const SizedBox(height: 12),
              _advice(
                'Catat berat dan tinggi badan anak secara berkala dengan alat ukur yang sesuai.',
              ),
              _advice(
                'Berikan makanan bergizi seimbang dan beragam sesuai usia serta alergi anak.',
              ),
              _advice(
                'Pantau perkembangan bersama Posyandu atau Puskesmas; jangan menilai status gizi hanya dari grafik.',
              ),
              _advice(
                'Jika berat turun, sulit makan, tampak sangat kurus, atau ada kekhawatiran tumbuh kembang, konsultasikan kepada tenaga kesehatan.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Informasi aplikasi bersifat edukatif. Acuan pengembangan: Permenkes No. 28 Tahun 2019 (AKG) dan No. 2 Tahun 2020 (Antropometri).',
          style: AppTheme.bodySm,
        ),
      ],
    );
  }

  Widget _chart(List<GrowthRecord> recent, int total) {
    final unit = _showWeight ? 'kg' : 'cm';
    final values = recent
        .map((r) => _showWeight ? r.weight : r.height)
        .toList();
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.show_chart, 'Grafik pertumbuhan'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _tab(
                  'Berat badan',
                  _showWeight,
                  () => setState(() => _showWeight = true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tab(
                  'Tinggi badan',
                  !_showWeight,
                  () => setState(() => _showWeight = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (values.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 26),
              child: Center(
                child: Text(
                  'Belum ada pengukuran bertanggal yang dapat ditampilkan.',
                  textAlign: TextAlign.center,
                  style: AppTheme.bodySm,
                ),
              ),
            )
          else ...[
            Text(
              _measurement(values.last, unit),
              style: AppTheme.headlineLgMobile,
            ),
            const SizedBox(height: 4),
            Text('Pengukuran terakhir pada grafik', style: AppTheme.bodySm),
            const SizedBox(height: 8),
            SizedBox(
              height: 230,
              width: double.infinity,
              child: CustomPaint(
                painter: _GrowthLinePainter(
                  values: values,
                  dates: recent.map((r) => _shortDate(r.date)).toList(),
                  unit: unit,
                ),
              ),
            ),
            Text(
              'Menampilkan ${recent.length} dari $total pengukuran valid. Jarak antar titik mengikuti urutan pengukuran, bukan selang hari.',
              style: AppTheme.bodySm,
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Grafik ini menunjukkan perubahan ukuran, bukan zona aman atau diagnosis status gizi.',
            style: AppTheme.bodySm,
          ),
        ],
      ),
    );
  }

  Widget _historyCard(GrowthRecord record) => _innerCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _recordHeader(record),
        const SizedBox(height: 12),
        _metrics([
          _metric('Berat badan', _measurement(record.weight, 'kg')),
          _metric(
            'Tinggi badan',
            _measurement(record.height, 'cm'),
            cyan: true,
          ),
        ]),
      ],
    ),
  );

  Widget _journalCard(GrowthRecord record) => _innerCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _recordHeader(record),
        if (record.conditions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Kondisi tercatat', style: AppTheme.labelLg),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: record.conditions
                .map(
                  (condition) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryFixed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      condition,
                      style: AppTheme.bodySm.copyWith(
                        color: AppTheme.onPrimaryFixedVariant,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        if (record.note.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Catatan orang tua', style: AppTheme.labelLg),
          const SizedBox(height: 5),
          Text(record.note, style: AppTheme.bodyMd),
        ],
      ],
    ),
  );

  Widget _recordHeader(GrowthRecord record) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(
        Icons.calendar_month_outlined,
        color: AppTheme.primary,
        size: 20,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(record.date, style: AppTheme.labelLg),
            const SizedBox(height: 3),
            Text(
              record.facility.trim().isEmpty
                  ? 'Lokasi belum dicatat'
                  : record.facility,
              style: AppTheme.bodySm,
            ),
            const SizedBox(height: 3),
            Text(
              record.position == 'terlentang'
                  ? 'Posisi: Terlentang'
                  : record.position == 'berdiri'
                  ? 'Posisi: Berdiri'
                  : 'Posisi belum tercatat',
              style: AppTheme.bodySm,
            ),
          ],
        ),
      ),
    ],
  );

  String _measurement(double? value, String unit) {
    if (value == null || !value.isFinite || value <= 0) {
      return '—';
    }
    return '${value.toStringAsFixed(1)} $unit';
  }

  Widget _card(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.outlineVariant),
    ),
    child: child,
  );

  Widget _innerCard(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTheme.outlineVariant),
    ),
    child: child,
  );

  Widget _sectionTitle(IconData icon, String title) => Row(
    children: [
      Icon(icon, color: AppTheme.primary, size: 22),
      const SizedBox(width: 8),
      Expanded(child: Text(title, style: AppTheme.headlineMd)),
    ],
  );

  Widget _metrics(List<Widget> items) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth < 240 ? 1 : 2;
      final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map((item) => SizedBox(width: width, child: item))
            .toList(),
      );
    },
  );

  Widget _metric(String label, String value, {bool cyan = false}) => Container(
    constraints: const BoxConstraints(minHeight: 82),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cyan ? const Color(0xFFE6FAFF) : AppTheme.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.bodySm),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTheme.labelLg.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.onSurface,
          ),
        ),
      ],
    ),
  );

  Widget _button(String label, VoidCallback? onPressed) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_rounded),
          const SizedBox(width: 8),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    ),
  );

  Widget _tab(String label, bool selected, VoidCallback onTap) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primaryFixed : AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTheme.labelMd.copyWith(
          color: selected
              ? AppTheme.onPrimaryFixedVariant
              : AppTheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );

  Widget _advice(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: AppTheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppTheme.bodySm)),
      ],
    ),
  );

  DateTime _recordDate(String value) {
    final months = <String, int>{
      'januari': 1,
      'februari': 2,
      'maret': 3,
      'april': 4,
      'mei': 5,
      'juni': 6,
      'juli': 7,
      'agustus': 8,
      'september': 9,
      'oktober': 10,
      'november': 11,
      'desember': 12,
    };
    final parts = value.trim().toLowerCase().split(RegExp(r'\s+'));
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = months[parts[1]];
      final year = int.tryParse(parts[2]);
      if (day != null &&
          month != null &&
          year != null &&
          day >= 1 &&
          day <= 31) {
        final date = DateTime(year, month, day);
        if (date.year == year && date.month == month && date.day == day) {
          return date;
        }
      }
    }
    final slash = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$')
        .firstMatch(value.trim());
    if (slash != null) {
      final day = int.parse(slash.group(1)!);
      final month = int.parse(slash.group(2)!);
      var year = int.parse(slash.group(3)!);
      if (year < 100) {
        year += 2000;
      }
      final parsed = DateTime(year, month, day);
      if (parsed.year == year && parsed.month == month && parsed.day == day) {
        return parsed;
      }
    }
    return DateTime.tryParse(value) ?? DateTime(1900);
  }

  String _shortDate(String input) {
    final date = _recordDate(input);
    if (date.year == 1900) {
      return input.length > 10 ? input.substring(0, 10) : input;
    }
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${two(date.year % 100)}';
  }
}

/// Grafik nilai pengukuran sesungguhnya, bukan grafik Z-score.
/// Sumbu Y menggunakan rentang "nice numbers" agar tick mudah dibaca.
/// Sumbu X hanya memberi label maksimal 3 tanggal supaya tidak bertabrakan.
class _GrowthLinePainter extends CustomPainter {
  final List<double> values;
  final List<String> dates;
  final String unit;

  _GrowthLinePainter({
    required this.values,
    required this.dates,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width < 100 || size.height < 100) {
      return;
    }

    const left = 46.0;
    const right = 12.0;
    const top = 20.0;
    const bottom = 38.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    if (plot.width <= 0 || plot.height <= 0) {
      return;
    }

    final smallest = values.reduce(math.min);
    final largest = values.reduce(math.max);
    final spread = largest - smallest;
    // Tambahkan ruang visual saat seluruh nilai sama (tidak berarti ada perubahan).
    final padding = spread > 0 ? spread * 0.18 : (unit == 'kg' ? 0.5 : 2.0);
    final desiredMin = math.max(0.0, smallest - padding);
    final desiredMax = largest + padding;
    final step = _niceStep((desiredMax - desiredMin) / 4);
    final axisMin = (desiredMin / step).floorToDouble() * step;
    var axisMax = (desiredMax / step).ceilToDouble() * step;
    if (axisMax <= axisMin) {
      axisMax = axisMin + step;
    }
    final tickCount = ((axisMax - axisMin) / step).round();

    final gridPaint = Paint()
      ..color = const Color(0xFFDBE5F5)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = AppTheme.outlineVariant
      ..strokeWidth = 1;
    final labelStyle = const TextStyle(
      fontSize: 10,
      color: AppTheme.onSurfaceVariant,
    );
    for (var i = 0; i <= tickCount; i++) {
      final tick = axisMin + step * i;
      final y =
          plot.bottom - (tick - axisMin) / (axisMax - axisMin) * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawLabel(
        canvas,
        _formatNumber(tick, step),
        Offset(plot.left - 7, y),
        style: labelStyle,
        alignRight: true,
        centerY: true,
      );
    }
    canvas.drawLine(
      Offset(plot.left, plot.top),
      Offset(plot.left, plot.bottom),
      axisPaint,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      axisPaint,
    );
    _drawLabel(canvas, unit, const Offset(2, 3), style: labelStyle);

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? plot.center.dx
          : plot.left + (i / (values.length - 1)) * plot.width;
      final y =
          plot.bottom -
          ((values[i] - axisMin) / (axisMax - axisMin)) * plot.height;
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final area = Path.from(path)
        ..lineTo(points.last.dx, plot.bottom)
        ..lineTo(points.first.dx, plot.bottom)
        ..close();
      canvas.drawPath(
        area,
        Paint()..color = AppTheme.primaryFixed.withValues(alpha: 0.55),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = AppTheme.primary
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final point in points) {
      canvas.drawCircle(point, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(point, 3.3, Paint()..color = AppTheme.primary);
    }

    // Tanggal maksimal tiga titik yang terpisah secara merata.
    final indices = <int>{0, values.length ~/ 2, values.length - 1}.toList()
      ..sort();
    for (final index in indices) {
      if (index >= dates.length) {
        continue;
      }
      final painter = TextPainter(
        text: TextSpan(text: dates[index], style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: 66);
      final centerX = points[index].dx;
      final x = (centerX - painter.width / 2)
          .clamp(0.0, size.width - painter.width)
          .toDouble();
      painter.paint(canvas, Offset(x, plot.bottom + 11));
    }
  }

  double _niceStep(double raw) {
    if (raw <= 0 || !raw.isFinite) {
      return 1;
    }
    final magnitude = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    final fraction = raw / magnitude;
    final double rounded = fraction <= 1
        ? 1.0
        : fraction <= 2
        ? 2.0
        : fraction <= 2.5
        ? 2.5
        : fraction <= 5
        ? 5.0
        : 10.0;
    return rounded * magnitude;
  }

  String _formatNumber(double number, double step) {
    if (step >= 1 && step == step.roundToDouble()) {
      return number.toStringAsFixed(0);
    }
    if (step >= 0.1) {
      return number.toStringAsFixed(1);
    }
    return number.toStringAsFixed(2);
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset position, {
    required TextStyle style,
    bool alignRight = false,
    bool centerY = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        alignRight ? position.dx - painter.width : position.dx,
        centerY ? position.dy - painter.height / 2 : position.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _GrowthLinePainter old) {
    if (old.unit != unit ||
        old.values.length != values.length ||
        old.dates.length != dates.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (old.values[i] != values[i] || old.dates[i] != dates[i]) {
        return true;
      }
    }
    return false;
  }
}
