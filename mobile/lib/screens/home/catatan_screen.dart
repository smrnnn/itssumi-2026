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

  int? _selected;
  int _visibleCount = 5;

  void _resetSelection() {
    _selected = null;
    _visibleCount = 5;
  }

  @override
  void didUpdateWidget(covariant CatatanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.childData != oldWidget.childData) {
      _resetSelection();
      _filterYear = 0;
      _filterMonth = 0;
    }
  }

  Future<void> _openGrowthForm([int? recordId]) async {
    if (_openingForm) return;
    setState(() => _openingForm = true);
    try {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => UpdateGrowthScreen(
            recordId: recordId,
            expectedChildId: widget.childData?.id,
          ),
        ),
      );
      if (!mounted) return;
      if (result == true) {
        _filterYear = 0;
        _filterMonth = 0;
        _resetSelection();
        widget.onDataUpdated();
      }
    } finally {
      if (mounted) setState(() => _openingForm = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      child: !widget.hasData || child == null
          ? _emptyState()
          : _withData(child),
    );
  }

  Widget _emptyState() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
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
    final years =
        records
            .map((r) => _recordDate(r.date).year)
            .where((y) => y != 1900)
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final filtered = _filtered(records);
    final points = filtered.where(_isValid).toList().reversed.toList();
    final shown = filtered.take(_visibleCount).toList();
    final month = _filterMonth == 0 ? '' : _monthName(_filterMonth);
    final year = _filterYear == 0 ? '' : _filterYear.toString();
    final period = '$month $year'.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _profile(child),
        const SizedBox(height: 14),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  Text('Grafik pertumbuhan', style: AppTheme.headlineMd),
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AppTheme.surfaceContainer,
                      foregroundColor: AppTheme.onPrimaryFixedVariant,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    onPressed: () => _pickPeriod(years),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 15),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            period.isEmpty ? 'Semua' : period,
                            style: AppTheme.labelMd,
                          ),
                        ),
                        const Icon(Icons.expand_more, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
              if (points.isNotEmpty)
                _chart(points)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    records.isEmpty
                        ? 'Belum ada pengukuran.'
                        : 'Tidak ada data grafik pada periode ini.',
                    style: AppTheme.bodyMd,
                    textAlign: TextAlign.center,
                  ),
                ),
              if (filtered.isEmpty && (_filterMonth != 0 || _filterYear != 0))
                TextButton(
                  onPressed: () => setState(() {
                    _filterMonth = 0;
                    _filterYear = 0;
                    _resetSelection();
                  }),
                  child: const Text('Tampilkan semua'),
                ),
            ],
          ),
        ),
        if (filtered.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Riwayat pengukuran', style: AppTheme.headlineMd),
              ),
              Text('${filtered.length} catatan', style: AppTheme.bodySm),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, record) in shown.indexed)
            _historyRow(
              record,
              identical(record, records.first),
              i,
              shown.length,
            ),
          if (filtered.length > _visibleCount)
            TextButton(
              onPressed: () => setState(() => _visibleCount += 5),
              child: const Text('Lihat lebih banyak'),
            ),
        ],
      ],
    );
  }

  Widget _profile(ChildProfile child) {
    final name = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.child_care_rounded,
            size: 26,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                child.name,
                style: AppTheme.headlineMd.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                CalculationHelper.calculateAge(child.birthDate),
                style: AppTheme.bodySm.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
    final add = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.onPrimaryFixedVariant,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 13),
      ),
      onPressed: _openingForm ? null : () => _openGrowthForm(),
      icon: const Icon(Icons.add_rounded, size: 19),
      label: const Text('Catat'),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff3048ac), Color(0xff4965d5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Stack(
        children: [
          for (final radius in [74.0, 98.0])
            Positioned(
              right: 13.0 - radius,
              top: -radius - 6,
              child: Container(
                width: radius * 2,
                height: radius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withAlpha(15),
                    width: 18,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth <
                    MediaQuery.textScalerOf(context).scale(226)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [name, const SizedBox(height: 10), add],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: name),
                    const SizedBox(width: 6),
                    add,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPeriod(List<int> years) async {
    var year = _filterYear;
    var month = _filterMonth;
    final chosen = await showModalBottomSheet<(int, int)>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Periode pengukuran', style: AppTheme.headlineMd),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                initialValue: year,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Tahun',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: 0, child: Text('Semua tahun')),
                  for (final y in years)
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (v) => year = v ?? 0,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: month,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Bulan',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: 0, child: Text('Semua bulan')),
                  for (var i = 1; i <= 12; i++)
                    DropdownMenuItem(value: i, child: Text(_monthName(i))),
                ],
                onChanged: (v) => month = v ?? 0,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(sheet, (year, month)),
                child: const Text('Terapkan'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(sheet, (0, 0)),
                child: const Text('Tampilkan semua'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || chosen == null) return;
    setState(() {
      _filterYear = chosen.$1;
      _filterMonth = chosen.$2;
      _resetSelection();
    });
  }

  String _monthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[month - 1];
  }

  static const _teal = Color(0xff087f78);
  Color get _accent => _showWeight ? AppTheme.primary : _teal;

  Widget _reading(IconData icon, Color color, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 5),
      Flexible(child: Text(value, style: AppTheme.bodyMd)),
    ],
  );

  Widget _historyRow(GrowthRecord record, bool latest, int i, int count) {
    return Stack(
      children: [
        if (count > 1)
          Positioned(
            left: 7,
            top: i == 0 ? 25 : 0,
            bottom: i == count - 1 ? null : 0,
            height: i == count - 1 ? 25 : null,
            child: Container(width: 2, color: const Color(0xffcfdbf7)),
          ),
        Positioned(
          top: 18,
          left: 1,
          child: Container(
            height: 14,
            width: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: latest ? AppTheme.primary : const Color(0xff91a9e8),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0xffbaccfa), spreadRadius: 1),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 25, bottom: 10),
          child: _innerCard(
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _prettyDate(record.date),
                            style: AppTheme.labelLg,
                          ),
                          if (latest)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                'Terbaru',
                                style: AppTheme.labelMd.copyWith(
                                  fontSize: 11,
                                  color: AppTheme.onPrimaryFixedVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 14,
                        runSpacing: 5,
                        children: [
                          _reading(
                            Icons.monitor_weight_outlined,
                            AppTheme.primary,
                            _measurement(record.weight, 'kg'),
                          ),
                          _reading(
                            Icons.straighten_rounded,
                            _teal,
                            _measurement(record.height, 'cm'),
                          ),
                        ],
                      ),
                      if (record.facility.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(record.facility, style: AppTheme.bodySm),
                      ],
                    ],
                  ),
                ),
                if (record.id != null)
                  IconButton(
                    tooltip: 'Koreksi pengukuran',
                    onPressed: _openingForm
                        ? null
                        : () => _openGrowthForm(record.id),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppTheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _prettyDate(String input) {
    final d = _recordDate(input);
    return d.year == 1900 ? input : '${d.day} ${_monthName(d.month)} ${d.year}';
  }

  Widget _chart(List<GrowthRecord> points) {
    final unit = _showWeight ? 'kg' : 'cm';
    final values = points
        .map((item) => _showWeight ? item.weight : item.height)
        .toList();
    final dates = points.map((item) => _shortDate(item.date)).toList();
    final index = _selected ?? points.length - 1;
    final label = _measurement(values[index], unit);
    final date = _prettyDate(points[index].date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              label,
              style: AppTheme.headlineLgMobile.copyWith(
                color: AppTheme.onPrimaryFixedVariant,
              ),
            ),
            Text(date, style: AppTheme.labelLg),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = math.max(
              constraints.maxWidth,
              76.0 + 52.0 * (points.length - 1),
            );
            return SingleChildScrollView(
              key: ValueKey('plot-$_filterYear-$_filterMonth-${points.length}'),
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Semantics(
                label: _showWeight ? 'Berat badan' : 'Tinggi badan',
                value: '$date, $label',
                onIncrease: index + 1 < points.length
                    ? () => setState(() => _selected = index + 1)
                    : null,
                onDecrease: index > 0
                    ? () => setState(() => _selected = index - 1)
                    : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (tap) {
                    final fraction =
                        ((tap.localPosition.dx - _GrowthLinePainter.left) /
                                (width -
                                    _GrowthLinePainter.left -
                                    _GrowthLinePainter.right))
                            .clamp(0.0, 1.0);
                    setState(
                      () =>
                          _selected = (fraction * (points.length - 1)).round(),
                    );
                  },
                  child: CustomPaint(
                    size: Size(width, 180),
                    painter: _GrowthLinePainter(
                      values: values,
                      dates: dates,
                      unit: unit,
                      selected: index,
                      tooltip: _selected == null ? null : '$date · $label',
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (points.length > 1)
          Text(
            points.length > 5
                ? 'Geser grafik atau ketuk titik pengukuran.'
                : 'Ketuk titik untuk melihat pengukuran.',
            textAlign: TextAlign.center,
            style: AppTheme.bodySm,
          ),
      ],
    );
  }

  String _measurement(double? value, String unit) {
    if (value == null || !value.isFinite || value <= 0) return '—';
    final number = value
        .toString()
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceAll('.', ',');
    return '$number $unit';
  }

  Widget _card(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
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

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    final color = selected ? Colors.white : AppTheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? _accent : AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  label == 'Berat badan'
                      ? Icons.monitor_weight_outlined
                      : Icons.straighten_rounded,
                  color: color,
                  size: 17,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTheme.labelMd.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
  final int selected;
  final String? tooltip;
  static const left = 39.0;
  static const right = 27.0;

  _GrowthLinePainter({
    required this.values,
    required this.dates,
    required this.unit,
    required this.selected,
    required this.tooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width < 100 || size.height < 100) return;

    final accent = unit == 'kg' ? AppTheme.primary : const Color(0xff087f78);
    const top = 35.0;
    const bottom = 38.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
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
    const labelStyle = TextStyle(
      fontSize: 11,
      color: AppTheme.onSurfaceVariant,
    );

    for (var i = 0; i <= tickCount; i++) {
      final tick = axisMin + step * i;
      final y =
          plot.bottom - (tick - axisMin) / (axisMax - axisMin) * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawLabel(
        canvas,
        _formatNumber(tick, step).replaceAll('.', ','),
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
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [accent.withAlpha(75), accent.withAlpha(3)],
          ).createShader(plot),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = accent
          ..strokeWidth = 2.8
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final point in points) {
      canvas.drawCircle(point, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(point, 3.3, Paint()..color = accent);
    }

    canvas.drawCircle(
      points[selected],
      9,
      Paint()..color = accent.withAlpha(50),
    );
    canvas.drawCircle(points[selected], 6, Paint()..color = accent);
    canvas.drawCircle(points[selected], 2.7, Paint()..color = Colors.white);
    if (tooltip != null) {
      final p = points[selected];
      final tip = TextPainter(
        text: TextSpan(
          text: tooltip,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width - 22);
      final x = (p.dx - tip.width / 2)
          .clamp(10.0, size.width - tip.width - 10)
          .toDouble();
      final y = math.max(6.0, p.dy - tip.height - 18);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 8, y - 5, tip.width + 16, tip.height + 10),
          const Radius.circular(9),
        ),
        Paint()..color = AppTheme.onSurface,
      );
      tip.paint(canvas, Offset(x, y));
    }
    final indices = <int>{
      0,
      if (plot.width >= 190) values.length ~/ 2,
      values.length - 1,
    }.toList()..sort();
    for (final index in indices) {
      if (index >= dates.length) continue;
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
    if (raw <= 0 || !raw.isFinite) return 1;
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
    if (step >= 0.1 && (step * 10).roundToDouble() == step * 10) {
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
    if (old.tooltip != tooltip ||
        old.selected != selected ||
        old.unit != unit ||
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
