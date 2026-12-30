import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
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
  int _filterYear = 0;
  int _filterMonth = 0;

  Future<void> _openGrowthForm() async {
    if (_openingForm) return;
    setState(() => _openingForm = true);
    try {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(builder: (_) => const UpdateGrowthScreen()),
      );
      if (!mounted) return;
      if (result == true) widget.onDataUpdated();
    } finally {
      if (mounted) setState(() => _openingForm = false);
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
      Text('Catatan pertumbuhan', style: AppTheme.headlineLgMobile),
      const SizedBox(height: 6),
      Text('Riwayat pengukuran anak.', style: AppTheme.bodySm),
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
              'Belum ada catatan',
              style: AppTheme.headlineMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan profil balita untuk mulai mencatat pengukuran.',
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

  List<GrowthRecord> _sortedRecords(ChildProfile child) {
    final indexed = child.history.asMap().entries.toList()
      ..sort((a, b) {
        final compare = _recordDate(a.value.date)
            .compareTo(_recordDate(b.value.date));
        return compare == 0 ? a.key.compareTo(b.key) : compare;
      });
    return indexed.map((entry) => entry.value).toList().reversed.toList();
  }

  bool _isValid(GrowthRecord r) =>
      _recordDate(r.date).year != 1900 &&
          r.weight.isFinite &&
          r.weight > 0 &&
          r.height.isFinite &&
          r.height > 0;

  List<GrowthRecord> _filtered(List<GrowthRecord> records) {
    return records.where((r) {
      final date = _recordDate(r.date);
      if (_filterYear != 0 && date.year != _filterYear) return false;
      if (_filterMonth != 0 && date.month != _filterMonth) return false;
      return true;
    }).toList();
  }

  Widget _withData(ChildProfile child) {
    final records = _sortedRecords(child);
    final validAscending = records.where(_isValid).toList().reversed.toList();
    final recent = validAscending.length > 6
        ? validAscending.sublist(validAscending.length - 6)
        : validAscending;
    final latest = records.isNotEmpty ? records.first : null;
    final filtered = _filtered(records);
    final years = records
        .map((r) => _recordDate(r.date).year)
        .where((y) => y != 1900)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final latestWeight = latest != null
        ? _measurement(latest.weight, 'kg')
        : _measurement(
      double.tryParse(child.weight.replaceAll(',', '.')),
      'kg',
    );
    final latestHeight = latest != null
        ? _measurement(latest.height, 'cm')
        : _measurement(
      double.tryParse(child.height.replaceAll(',', '.')),
      'cm',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _metrics([
                _metric('Berat badan terakhir', latestWeight),
                _metric('Tinggi badan terakhir', latestHeight, cyan: true),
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
        _button(
          'Catat tumbuh kembang',
          _openingForm ? null : _openGrowthForm,
        ),
        const SizedBox(height: 16),
        if (validAscending.isNotEmpty) _chart(recent, validAscending.length),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(Icons.history, 'Riwayat pengukuran'),
              const SizedBox(height: 12),
              _filters(years),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Text(
                  'Tidak ada pengukuran pada filter ini.',
                  style: AppTheme.bodyMd,
                )
              else
                ...filtered.map(
                      (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _historyRow(record),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filters(List<int> years) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _filterYear,
            isDense: true,
            decoration: const InputDecoration(
              labelText: 'Tahun',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            items: [
              const DropdownMenuItem(value: 0, child: Text('Semua')),
              ...years.map(
                    (year) => DropdownMenuItem(
                  value: year,
                  child: Text(year.toString()),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _filterYear = value ?? 0),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _filterMonth,
            isDense: true,
            decoration: const InputDecoration(
              labelText: 'Bulan',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            items: [
              const DropdownMenuItem(value: 0, child: Text('Semua')),
              ...List.generate(12, (i) => i + 1).map(
                    (month) => DropdownMenuItem(
                  value: month,
                  child: Text(_monthName(month)),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _filterMonth = value ?? 0),
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return names[month - 1];
  }

  Widget _historyRow(GrowthRecord record) => _innerCard(
    Row(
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
              const SizedBox(height: 4),
              Text(
                'BB ${_measurement(record.weight, 'kg')} · TB ${_measurement(record.height, 'cm')}',
                style: AppTheme.bodySm,
              ),
              if (record.facility.trim().isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(record.facility, style: AppTheme.bodySm),
              ],
            ],
          ),
        ),
      ],
    ),
  );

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
                  'Belum ada pengukuran bertanggal.',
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
            Text('Pengukuran terakhir', style: AppTheme.bodySm),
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
              'Menampilkan ${recent.length} pengukuran terbaru.',
              style: AppTheme.bodySm,
            ),
          ],
        ],
      ),
    );
  }

  String _measurement(double? value, String unit) {
    if (value == null || !value.isFinite || value <= 0) return '—';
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
      if (day != null && month != null && year != null &&
          day >= 1 && day <= 31) {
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
      if (year < 100) year += 2000;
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
    final padding = spread > 0 ? spread * 0.18 : (unit == 'kg' ? 0.5 : 2.0);
    final desiredMin = math.max(0.0, smallest - padding);
    final desiredMax = largest + padding;
    final step = _niceStep((desiredMax - desiredMin) / 4);
    final axisMin = (desiredMin / step).floorToDouble() * step;
    var axisMax = (desiredMax / step).ceilToDouble() * step;
    if (axisMax <= axisMin) axisMax = axisMin + step;
    final tickCount = ((axisMax - axisMin) / step).round();

    final gridPaint = Paint()
      ..color = const Color(0xFFDBE5F5)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = AppTheme.outlineVariant
      ..strokeWidth = 1;
    const labelStyle = TextStyle(fontSize: 10, color: AppTheme.onSurfaceVariant);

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
      final area = Path.from(path)
        ..lineTo(points.last.dx, plot.bottom)
        ..lineTo(points.first.dx, plot.bottom)
        ..close();
      canvas.drawPath(area, Paint()..color = AppTheme.primaryFixed.withValues(alpha: 0.55));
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
    if (step >= 0.1) return number.toStringAsFixed(1);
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
      if (old.values[i] != values[i] || old.dates[i] != dates[i]) return true;
    }
    return false;
  }
}