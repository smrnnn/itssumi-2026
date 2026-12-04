import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_assessment_notice.dart';

/// Catatan: grafik dan riwayat pengukuran nyata, tanpa jurnal porsi/kalori fiktif.
class CatatanScreen extends StatefulWidget {
  final bool hasData;
  final ChildProfile? childData;
  const CatatanScreen({super.key, required this.hasData, this.childData});

  @override
  State<CatatanScreen> createState() => _CatatanScreenState();
}

class _CatatanScreenState extends State<CatatanScreen> {
  bool showWeight = true;

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    if (!widget.hasData || child == null) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Belum ada data anak. Tambahkan profil anak dari Beranda.', textAlign: TextAlign.center),
      ));
    }
    final records = [...child.history]..sort((a, b) => _recordDate(a.date).compareTo(_recordDate(b.date)));
    final chartRecords = records.where((r) => r.weight.isFinite && r.height.isFinite && r.weight > 0 && r.height > 0).toList();
    final recentChartRecords = chartRecords.length > 6 ? chartRecords.sublist(chartRecords.length - 6) : chartRecords;
    final weight = double.tryParse(child.weight.replaceAll(',', '.'));
    final height = double.tryParse(child.height.replaceAll(',', '.'));
    // Bila riwayat belum ada, ukuran profil tidak dianggap sebagai data bertanggal.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Catatan Pertumbuhan', style: AppTheme.headlineMd),
        const SizedBox(height: 4),
        Text('Pantau catatan berat dan tinggi badan anak secara berkala.', style: AppTheme.bodySm),
        const SizedBox(height: 16),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(backgroundColor: AppTheme.primaryFixed, child: Icon(Icons.child_care, color: AppTheme.primary)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(child.name, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
              Text('${CalculationHelper.calculateAge(child.birthDate)} • ${child.gender}', style: AppTheme.bodySm),
            ])),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _metric('BB terakhir', weight == null ? '-' : '${weight.toStringAsFixed(1)} kg')),
            const SizedBox(width: 10),
            Expanded(child: _metric('TB terakhir', height == null ? '-' : '${height.toStringAsFixed(1)} cm')),
          ]),
        ])),
        const SizedBox(height: 12),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.show_chart, color: AppTheme.primary), const SizedBox(width: 8),
            Expanded(child: Text('Grafik Pertumbuhan', style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)))]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _tab('Berat Badan', showWeight, () => setState(() => showWeight = true))),
            const SizedBox(width: 8),
            Expanded(child: _tab('Tinggi Badan', !showWeight, () => setState(() => showWeight = false))),
          ]),
          const SizedBox(height: 14),
          if (recentChartRecords.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 34),
              child: Center(child: Text('Belum ada pengukuran untuk ditampilkan pada grafik.', textAlign: TextAlign.center)),
            )
          else ...[
            SizedBox(
              height: 230,
              width: double.infinity,
              child: CustomPaint(
                painter: _GrowthLinePainter(
                  values: recentChartRecords.map((r) => showWeight ? r.weight : r.height).toList(),
                  dates: recentChartRecords.map((r) => _shortDate(r.date)).toList(),
                  unit: showWeight ? 'kg' : 'cm',
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Menampilkan ${recentChartRecords.length} pengukuran terbaru${chartRecords.length > 6 ? ' dari ${chartRecords.length} data' : ''}. Riwayat lengkap tetap tersimpan di bawah.',
              style: AppTheme.bodySm,
            ),
          ],
          const SizedBox(height: 8),
          Text('Grafik ini hanya menunjukkan perubahan ukuran, bukan zona aman atau diagnosis status gizi.', style: AppTheme.bodySm),
        ])),
        const SizedBox(height: 12),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.history, color: AppTheme.primary), const SizedBox(width: 8),
            Text('Riwayat Pengukuran', style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold))]),
          const SizedBox(height: 10),
          if (records.isEmpty)
            const Text('Belum ada riwayat pengukuran yang tersimpan.')
          else
            ...records.reversed.map((record) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.calendar_month_outlined, color: AppTheme.primary, size: 17),
                    const SizedBox(width: 7),
                    Expanded(child: Text(record.date, style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold))),
                  ]),
                  const SizedBox(height: 7),
                  Text('BB ${record.weight.toStringAsFixed(1)} kg  •  TB ${record.height.toStringAsFixed(1)} cm',
                      style: AppTheme.bodySm),
                  if (record.facility.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text('Tempat: ${record.facility}', style: AppTheme.bodySm),
                  ],
                  if (record.conditions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, runSpacing: 6, children: record.conditions.map((condition) =>
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(color: AppTheme.primaryFixed, borderRadius: BorderRadius.circular(20)),
                          child: Text(condition, style: AppTheme.bodySm),
                        )).toList()),
                  ],
                  if (record.note.trim().isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.edit_note, color: AppTheme.primary, size: 19),
                      const SizedBox(width: 6),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Catatan Bunda', style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(record.note, style: AppTheme.bodySm),
                      ])),
                    ]),
                  ],
                ]),
              ),
            )),
        ])),
        const SizedBox(height: 12),
        GrowthAssessmentNotice(child: child),
        const SizedBox(height: 12),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.lightbulb_outline, color: AppTheme.primary), const SizedBox(width: 8),
            Text('Saran Pertumbuhan Anak', style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold))]),
          const SizedBox(height: 10),
          _advice('Catat berat dan tinggi badan anak secara berkala dengan alat ukur yang sesuai.'),
          _advice('Berikan makanan bergizi seimbang dan beragam sesuai usia serta alergi anak.'),
          _advice('Pantau perkembangan bersama Posyandu atau Puskesmas; jangan menilai status gizi hanya dari grafik.'),
          _advice('Jika berat turun, sulit makan, tampak sangat kurus, atau ada kekhawatiran tumbuh kembang, segera konsultasikan kepada tenaga kesehatan.'),
        ])),
        const SizedBox(height: 8),
        Text('Acuan pengembangan: Permenkes No. 28 Tahun 2019 (AKG) dan No. 2 Tahun 2020 (Antropometri). Informasi aplikasi bersifat edukatif.',
            style: AppTheme.bodySm),
        const SizedBox(height: 30),
      ]),
    );
  }

  DateTime _recordDate(String value) {
    final months = <String, int>{
      'januari': 1, 'februari': 2, 'maret': 3, 'april': 4,
      'mei': 5, 'juni': 6, 'juli': 7, 'agustus': 8,
      'september': 9, 'oktober': 10, 'november': 11, 'desember': 12,
    };
    final parts = value.trim().toLowerCase().split(RegExp(r'\s+'));
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = months[parts[1]];
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null && day >= 1 && day <= 31) {
        final date = DateTime(year, month, day);
        if (date.year == year && date.month == month && date.day == day) return date;
      }
    }
    final slash = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$').firstMatch(value.trim());
    if (slash != null) {
      final day = int.parse(slash.group(1)!);
      final month = int.parse(slash.group(2)!);
      var year = int.parse(slash.group(3)!);
      if (year < 100) year += 2000;
      final parsed = DateTime(year, month, day);
      if (parsed.year == year && parsed.month == month && parsed.day == day) return parsed;
    }
    return DateTime.tryParse(value) ?? DateTime(1900);
  }

  String _shortDate(String input) {
    final date = _recordDate(input);
    if (date.year == 1900) return input.length > 10 ? '${input.substring(0, 10)}' : input;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${two(date.year % 100)}';
  }

  Widget _card(Widget child) => Container(width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.65))), child: child);

  Widget _metric(String label, String value) => Container(padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTheme.bodySm), const SizedBox(height: 4),
        Text(value, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
      ]));

  Widget _tab(String label, bool selected, VoidCallback onTap) => InkWell(
    borderRadius: BorderRadius.circular(10), onTap: onTap,
    child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: selected ? AppTheme.primaryFixed : AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10)),
        child: Text(label, textAlign: TextAlign.center, style: AppTheme.labelMd.copyWith(
            color: selected ? AppTheme.onPrimaryFixedVariant : AppTheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal))),
  );

  Widget _advice(String text) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Padding(padding: EdgeInsets.only(top: 6), child: Icon(Icons.circle, size: 6, color: AppTheme.primary)),
    const SizedBox(width: 10), Expanded(child: Text(text, style: AppTheme.bodySm)),
  ],
  ));
}

/// Grafik nilai pengukuran sesungguhnya, bukan grafik Z-score.
/// Sumbu Y menggunakan rentang "nice numbers" agar tick mudah dibaca.
/// Sumbu X hanya memberi label maksimal 3 tanggal supaya tidak bertabrakan.
class _GrowthLinePainter extends CustomPainter {
  final List<double> values;
  final List<String> dates;
  final String unit;

  _GrowthLinePainter({required this.values, required this.dates, required this.unit});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width < 100 || size.height < 100) return;

    const left = 46.0;
    const right = 12.0;
    const top = 20.0;
    const bottom = 38.0;
    final plot = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    if (plot.width <= 0 || plot.height <= 0) return;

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
    if (axisMax <= axisMin) axisMax = axisMin + step;
    final tickCount = ((axisMax - axisMin) / step).round();

    final gridPaint = Paint()..color = const Color(0xFFE4EAE7)..strokeWidth = 1;
    final axisPaint = Paint()..color = const Color(0xFFBEC9C2)..strokeWidth = 1;
    final labelStyle = const TextStyle(fontSize: 10, color: Color(0xFF64746D));
    for (var i = 0; i <= tickCount; i++) {
      final tick = axisMin + step * i;
      final y = plot.bottom - (tick - axisMin) / (axisMax - axisMin) * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawLabel(canvas, _formatNumber(tick, step), Offset(plot.left - 7, y),
          style: labelStyle, alignRight: true, centerY: true);
    }
    canvas.drawLine(Offset(plot.left, plot.top), Offset(plot.left, plot.bottom), axisPaint);
    canvas.drawLine(Offset(plot.left, plot.bottom), Offset(plot.right, plot.bottom), axisPaint);
    _drawLabel(canvas, unit, const Offset(2, 3), style: labelStyle);

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? plot.center.dx
          : plot.left + (i / (values.length - 1)) * plot.width;
      final y = plot.bottom - ((values[i] - axisMin) / (axisMax - axisMin)) * plot.height;
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, Paint()
        ..color = const Color(0xFF007A58)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round);
    }
    for (final point in points) {
      canvas.drawCircle(point, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(point, 3.3, Paint()..color = const Color(0xFF007A58));
    }

    // Tanggal maksimal tiga titik yang terpisah secara merata.
    final indices = <int>{0, values.length ~/ 2, values.length - 1}.toList()..sort();
    for (final index in indices) {
      if (index >= dates.length) continue;
      final painter = TextPainter(
        text: TextSpan(text: dates[index], style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: 66);
      final centerX = points[index].dx;
      final x = (centerX - painter.width / 2).clamp(0.0, size.width - painter.width).toDouble();
      painter.paint(canvas, Offset(x, plot.bottom + 11));
    }
  }

  double _niceStep(double raw) {
    if (raw <= 0 || !raw.isFinite) return 1;
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final fraction = raw / magnitude;
    final double rounded = fraction <= 1 ? 1.0 : fraction <= 2 ? 2.0 : fraction <= 2.5 ? 2.5 : fraction <= 5 ? 5.0 : 10.0;
    return rounded * magnitude;
  }

  String _formatNumber(double number, double step) {
    if (step >= 1) return number.round().toString();
    if (step >= 0.1) return number.toStringAsFixed(1);
    return number.toStringAsFixed(2);
  }

  void _drawLabel(Canvas canvas, String text, Offset position, {
    required TextStyle style, bool alignRight = false, bool centerY = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(
      alignRight ? position.dx - painter.width : position.dx,
      centerY ? position.dy - painter.height / 2 : position.dy,
    ));
  }

  @override
  bool shouldRepaint(covariant _GrowthLinePainter old) {
    if (old.unit != unit || old.values.length != values.length || old.dates.length != dates.length) return true;
    for (var i = 0; i < values.length; i++) {
      if (old.values[i] != values[i] || old.dates[i] != dates[i]) return true;
    }
    return false;
  }
}
