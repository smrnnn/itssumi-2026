import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../toddler/update_growth_screen.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_assessment_notice.dart';

class BerandaScreen extends StatelessWidget {
  final bool hasData;
  final ChildProfile? childData;
  final Function(int) onSwitchTab;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;

  const BerandaScreen({
    Key? key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!hasData) {
      return _buildEmptyDashboard(context);
    }
    return _buildBerandaWithData(context);
  }

  Widget _buildBerandaWithData(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Halo, Bunda/Ayah!", style: AppTheme.headlineLgMobile),
          Text("Pantau tumbuh kembang dan asupan gizi buah hati Anda hari ini.", style: AppTheme.bodySm.copyWith(color: AppTheme.onSurfaceVariant)),
          const SizedBox(height: 16),

          GrowthAssessmentNotice(child: childData),
          const SizedBox(height: 12),
          // Kartu Profil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5))),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                Text("PROFIL BALITA", style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 10)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text("${childData!.name} (${CalculationHelper.calculateAge(childData!.birthDate)})", style: AppTheme.headlineMd),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: AppTheme.primaryFixed, borderRadius: BorderRadius.circular(6)),
                                child: Text("Belum dinilai", style: AppTheme.labelMd.copyWith(color: AppTheme.onPrimaryFixedVariant, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              Text("•  TB: ${childData?.height ?? '-'} cm  •  BB: ${childData?.weight ?? '-'} kg", style: AppTheme.bodySm.copyWith(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.face, size: 40, color: AppTheme.outline),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => onSwitchTab(3),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Lihat Detail", style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold)),
                          const Icon(Icons.chevron_right, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
          const SizedBox(height: 16),

          // Grafik Pertumbuhan Dinamis
          _GrowthChartCard(childData: childData),
          const SizedBox(height: 16),

          // Aksi Cepat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Aksi Cepat", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
              Text("Fitur Utama", style: AppTheme.bodySm),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context: context,
                  icon: Icons.straighten,
                  color: AppTheme.primaryFixed,
                  iconColor: AppTheme.onPrimaryFixedVariant,
                  label: "Input\nTumbuh Kembang",
                  onTap: () async {
                    final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const UpdateGrowthScreen())
                    );
                    if (result == true) {
                      onDataUpdated();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  context: context,
                  icon: Icons.restaurant_menu,
                  color: AppTheme.tertiaryFixed,
                  iconColor: AppTheme.onTertiaryFixed,
                  label: "Rekomendasi\nMenu",
                  onTap: () => onSwitchTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Data menu tersaring berdasarkan usia & alergi tersedia di tab Menu.
          InkWell(
            onTap: () => onSwitchTab(1),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.5))),
              child: const Row(children: [
                Icon(Icons.restaurant_menu, color: AppTheme.primary),
                SizedBox(width: 12),
                Expanded(child: Text('Lihat rekomendasi menu sesuai usia dan alergi anak')),
                Icon(Icons.chevron_right, color: AppTheme.primary),
              ]),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildActionButton({required BuildContext context, required IconData icon, required Color color, required Color iconColor, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5))),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuHariIniCard(String title, String timeType, String time, String nutrition) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5))),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.restaurant, color: AppTheme.outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                      child: Text(timeType, style: AppTheme.labelMd.copyWith(fontSize: 10)),
                    ),
                    const SizedBox(width: 6),
                    Text(time, style: AppTheme.bodySm.copyWith(fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(title, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                Text(nutrition, style: AppTheme.bodySm.copyWith(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDashboard(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add, size: 80, color: AppTheme.primary),
          const SizedBox(height: 16),
          Text("Belum Ada Data Balita", style: AppTheme.headlineMd),
          const SizedBox(height: 8),
          Text("Silakan tambah data balita terlebih dahulu untuk\nmelihat analisis dan rekomendasi.", textAlign: TextAlign.center, style: AppTheme.bodyMd),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onAddData,
            child: const Text("Tambah Data Balita"),
          )
        ],
      ),
    );
  }
}

class _GrowthChartCard extends StatefulWidget {
  final ChildProfile? childData;
  const _GrowthChartCard({this.childData});

  @override
  State<_GrowthChartCard> createState() => _GrowthChartCardState();
}

class _GrowthChartCardState extends State<_GrowthChartCard> {
  bool _isWeightChart = true;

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

  @override
  Widget build(BuildContext context) {
    // Urutkan berdasarkan tanggal, bukan urutan input. Riwayat lama tidak dihapus.
    final records = [...?widget.childData?.history]
      ..sort((a, b) => _recordDate(a.date).compareTo(_recordDate(b.date)));
    final valid = records.where((r) =>
    r.weight.isFinite && r.height.isFinite && r.weight > 0 && r.height > 0
    ).toList();
    final recent = valid.length > 6 ? valid.sublist(valid.length - 6) : valid;
    final values = recent.map((r) => _isWeightChart ? r.weight : r.height).toList();
    final dates = recent.map((r) => _shortDate(r.date)).toList();
    final current = values.isEmpty ? null : values.last;
    final previous = values.length < 2 ? null : values[values.length - 2];
    final difference = current == null || previous == null ? null : current - previous;
    final unit = _isWeightChart ? 'kg' : 'cm';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.show_chart, color: AppTheme.primary, size: 21),
          const SizedBox(width: 8),
          Expanded(child: Text('Grafik Pertumbuhan Anak',
              style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 5),
        Text('Riwayat pengukuran • ${widget.childData?.name ?? 'Balita'}',
            style: AppTheme.labelMd.copyWith(color: AppTheme.onSurfaceVariant, fontSize: 11)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _tab('Berat Badan', _isWeightChart,
                  () => setState(() => _isWeightChart = true))),
          const SizedBox(width: 8),
          Expanded(child: _tab('Tinggi Badan', !_isWeightChart,
                  () => setState(() => _isWeightChart = false))),
        ]),
        const SizedBox(height: 12),
        if (current != null)
          Row(children: [
            Text('${current.toStringAsFixed(1)} $unit',
                style: AppTheme.headlineMd.copyWith(fontWeight: FontWeight.bold)),
            if (difference != null) ...[
              const SizedBox(width: 10),
              Flexible(child: Text(
                '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} $unit dari pengukuran sebelumnya',
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodySm.copyWith(
                    color: difference < 0 ? Colors.deepOrange : AppTheme.primary),
              )),
            ],
          ]),
        const SizedBox(height: 12),
        if (values.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(child: Text('Belum ada pengukuran untuk ditampilkan.',
                textAlign: TextAlign.center)),
          )
        else ...[
          SizedBox(height: 230, width: double.infinity,
            child: CustomPaint(painter: _GrowthLinePainter(
              values: values, dates: dates, unit: unit,
            )),
          ),
          const SizedBox(height: 4),
          Text('Menampilkan ${recent.length} pengukuran terbaru. Riwayat lengkap ada di Catatan.',
              style: AppTheme.bodySm),
        ],
        const SizedBox(height: 8),
        Text('Grafik hanya menunjukkan perubahan ukuran, bukan zona aman atau diagnosis status gizi.',
            style: AppTheme.bodySm),
      ]),
    );
  }

  Widget _tab(String title, bool active, VoidCallback onTap) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppTheme.primaryFixed : AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(title, textAlign: TextAlign.center,
          style: AppTheme.labelMd.copyWith(
            color: active ? AppTheme.onPrimaryFixedVariant : AppTheme.onSurfaceVariant,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          )),
    ),
  );
}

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
