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
    super.key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final child = childData;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Halo, Bunda/Ayah!', style: AppTheme.headlineLgMobile),
          const SizedBox(height: 6),
          Text(
            hasData && child != null
                ? 'Pantau tumbuh kembang dan asupan gizi buah hati hari ini.'
                : 'Selamat datang di aplikasi Rekomendasi Menu Gizi Balita.',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 18),
          if (hasData && child != null)
            ..._withData(context, child)
          else
            ..._emptyContent(),
        ],
      ),
    );
  }

  List<Widget> _emptyContent() {
    return [
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _HomeTag(
              label: 'Data balita belum tersedia',
              background: AppTheme.tertiaryFixed,
              foreground: AppTheme.onTertiaryFixed,
            ),
            const SizedBox(height: 14),
            Text(
              'Yuk, lengkapi data si kecil terlebih dahulu!',
              style: AppTheme.headlineMd,
            ),
            const SizedBox(height: 10),
            Text(
              'Rekomendasi menu gizi harian dan pemantauan tumbuh kembang membutuhkan usia, berat badan, tinggi badan dan riwayat alergi.',
              style: AppTheme.bodyMd.copyWith(
                color: AppTheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddData,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah data balita sekarang'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mengapa perlu mengisi data balita?',
              style: AppTheme.headlineMd,
            ),
            const SizedBox(height: 16),
            _benefit(
              '1',
              'Mengurangi risiko alergi',
              'Membantu menyaring resep berdasarkan alergi yang dicatat.',
            ),
            const SizedBox(height: 14),
            _benefit(
              '2',
              'Pantau tumbuh kembang sejak dini',
              'Catat berat dan tinggi badan secara berkala. Penilaian status gizi memerlukan standar resmi.',
            ),
            const SizedBox(height: 14),
            _benefit(
              '3',
              'Menu sesuai fase MPASI & balita',
              'Pilih rekomendasi makanan berdasarkan usia anak.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _HomeCard(
        background: AppTheme.surfaceContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Tips untuk orang tua', style: AppTheme.labelLg),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pantau pertumbuhan si kecil secara rutin dan konsultasikan hasil pengukurannya dengan petugas kesehatan di Posyandu atau Puskesmas.',
              style: AppTheme.bodySm.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _benefit(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.primaryFixed,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            number,
            style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.labelLg),
              const SizedBox(height: 4),
              Text(description, style: AppTheme.bodySm.copyWith(height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _withData(BuildContext context, ChildProfile child) {
    return [
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryFixed,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.child_care_rounded,
                    size: 36,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(child.name, style: AppTheme.headlineMd),
                      const SizedBox(height: 4),
                      Text(
                        '${CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
                        style: AppTheme.bodySm,
                      ),
                      const SizedBox(height: 8),
                      const _HomeTag(
                        label: 'Lihat penilaian per indeks',
                        background: AppTheme.tertiaryFixed,
                        foreground: AppTheme.onTertiaryFixed,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Berat badan',
                    '${child.weight} kg',
                    Icons.monitor_weight_outlined,
                    AppTheme.primaryFixed,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metric(
                    'Tinggi badan',
                    '${child.height} cm',
                    Icons.straighten_rounded,
                    AppTheme.cyanSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onSwitchTab(3),
                child: const Text('Lihat detail profil →'),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pengukuran terakhir: ${child.lastUpdated}',
                      style: AppTheme.bodySm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      GrowthAssessmentNotice(child: child),
      const SizedBox(height: 14),
      _GrowthChartCard(childData: child),
      const SizedBox(height: 22),
      Text('Aksi cepat', style: AppTheme.headlineMd),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _action(
              icon: Icons.straighten_rounded,
              label: 'Input data tumbuh kembang',
              onTap: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const UpdateGrowthScreen()),
                );
                if (result == true && context.mounted) {
                  onDataUpdated();
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _action(
              icon: Icons.restaurant_menu_rounded,
              label: 'Rekomendasi menu',
              onTap: () => onSwitchTab(1),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: Text('Menu pilihan hari ini', style: AppTheme.headlineMd),
          ),
          TextButton(
            onPressed: () => onSwitchTab(1),
            child: const Text('Lihat semua'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: AppTheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rekomendasi untuk ${child.name}',
                        style: AppTheme.labelLg,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lihat pilihan menu berdasarkan usia dan alergi yang dicatat.',
                        style: AppTheme.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onSwitchTab(1),
                child: const Text('Lihat rekomendasi menu'),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _metric(String label, String value, IconData icon, Color background) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(height: 6),
          Text(label, style: AppTheme.bodySm),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTheme.headlineMd.copyWith(
              color: AppTheme.onPrimaryFixedVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 110),
        padding: const EdgeInsets.all(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.primary, size: 25),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final Widget child;
  final Color background;

  const _HomeCard({required this.child, this.background = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: AppTheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.onSurface.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _HomeTag extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _HomeTag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTheme.labelMd.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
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

  @override
  Widget build(BuildContext context) {
    // Urutkan berdasarkan tanggal, bukan urutan input. Riwayat lama tidak dihapus.
    final records = [...?widget.childData?.history]
      ..sort((a, b) => _recordDate(a.date).compareTo(_recordDate(b.date)));
    final valid = records
        .where(
          (r) =>
              r.weight.isFinite &&
              r.height.isFinite &&
              r.weight > 0 &&
              r.height > 0,
        )
        .toList();
    final recent = valid.length > 6 ? valid.sublist(valid.length - 6) : valid;
    final values = recent
        .map((r) => _isWeightChart ? r.weight : r.height)
        .toList();
    final dates = recent.map((r) => _shortDate(r.date)).toList();
    final current = values.isEmpty ? null : values.last;
    final previous = values.length < 2 ? null : values[values.length - 2];
    final difference = current == null || previous == null
        ? null
        : current - previous;
    final unit = _isWeightChart ? 'kg' : 'cm';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart, color: AppTheme.primary, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Grafik Pertumbuhan Anak',
                  style: AppTheme.headlineMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Riwayat pengukuran • ${widget.childData?.name ?? 'Balita'}',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _tab(
                  'Berat Badan',
                  _isWeightChart,
                  () => setState(() => _isWeightChart = true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tab(
                  'Tinggi Badan',
                  !_isWeightChart,
                  () => setState(() => _isWeightChart = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (current != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${current.toStringAsFixed(1)} $unit',
                  style: AppTheme.headlineLgMobile,
                ),
                if (difference != null)
                  Text(
                    '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} $unit dari pengukuran sebelumnya',
                    style: AppTheme.bodySm,
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (values.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  'Belum ada pengukuran untuk ditampilkan.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 230,
              width: double.infinity,
              child: CustomPaint(
                painter: _GrowthLinePainter(
                  values: values,
                  dates: dates,
                  unit: unit,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Menampilkan ${recent.length} pengukuran terbaru. Riwayat lengkap ada di Catatan.',
              style: AppTheme.bodySm,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Grafik hanya menunjukkan perubahan ukuran, bukan zona aman atau diagnosis status gizi.',
            style: AppTheme.bodySm,
          ),
        ],
      ),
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
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: AppTheme.labelMd.copyWith(
          color: active
              ? AppTheme.onPrimaryFixedVariant
              : AppTheme.onSurfaceVariant,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}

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
      canvas.drawPath(area, Paint()..color = AppTheme.primaryFixed);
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
    if ((number - number.round()).abs() < 1e-8) {
      return number.round().toString();
    }
    return number.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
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
