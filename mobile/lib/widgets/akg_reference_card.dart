import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/child_profile.dart';
import '../models/nutrition_result.dart';
import '../services/api_client.dart';
import '../services/nutrition_api_service.dart';

class AkgReferenceCard extends StatefulWidget {
  final ChildProfile child;

  const AkgReferenceCard({super.key, required this.child});

  @override
  State<AkgReferenceCard> createState() => _AkgReferenceCardState();
}

class _AkgReferenceCardState extends State<AkgReferenceCard> {
  Future<AkgResult>? _future;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(covariant AkgReferenceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child != widget.child) {
      _prepare();
    }
  }

  void _prepare() {
    final id = widget.child.id;
    _future = id == null ? null : _load(id);
  }

  Future<AkgResult> _load(int childId) async {
    final api = await NutritionApiService.open();
    final data = await api.getAkg(childId: childId);
    return AkgResult.fromApi(data, expectedChildId: childId);
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Acuan gizi harian (AKG)', style: AppTheme.headlineMd),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _metric(
    String label,
    num value,
    String unit,
    Color color,
    IconData icon,
  ) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary, size: 21),
          const SizedBox(height: 8),
          Text(label, style: AppTheme.labelMd),
          const SizedBox(height: 4),
          Text(displayNutritionNumber(value), style: AppTheme.headlineMd),
          Text(unit, style: AppTheme.bodySm),
        ],
      ),
    );
  }

  Widget _metrics(AkgResult result) {
    final items = [
      _metric(
        'Energi',
        result.energy,
        'kkal',
        const Color(0xFFFFF9DB),
        Icons.bolt_outlined,
      ),
      _metric(
        'Protein',
        result.protein,
        'gram',
        const Color(0xFFEDF2FE),
        Icons.egg_outlined,
      ),
      _metric(
        'Lemak',
        result.fat,
        'gram',
        const Color(0xFFFFF0E4),
        Icons.opacity,
      ),
      _metric(
        'Karbohidrat',
        result.carbohydrate,
        'gram',
        const Color(0xFFEDF2FE),
        Icons.rice_bowl_outlined,
      ),
      _metric(
        'Serat',
        result.fiber,
        'gram',
        const Color(0xFFE8F6ED),
        Icons.eco_outlined,
      ),
      _metric(
        'Cairan',
        result.water,
        'ml',
        const Color(0xFFE6FAFF),
        Icons.water_drop_outlined,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 260 ? 1 : 2;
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
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) {
      return _card([
        Text('Profil anak belum tersedia.', style: AppTheme.bodySm),
      ]);
    }

    return FutureBuilder<AkgResult>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _card([
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text('Memuat referensi AKG...', style: AppTheme.bodySm),
          ]);
        }
        final result = snapshot.data;
        if (snapshot.hasError || result == null) {
          final error = snapshot.error;
          return _card([
            Text(
              error is ApiException
                  ? error.message
                  : 'Referensi AKG belum dapat dimuat.',
              style: AppTheme.bodySm,
            ),
            TextButton(
              onPressed: () => setState(_prepare),
              child: const Text('Coba lagi'),
            ),
          ]);
        }
        return _card([
          Text('Kelompok: ${result.category}', style: AppTheme.labelLg),
          const SizedBox(height: 4),
          Text(
            'Usia ${result.ageMonths} bulan • acuan ${result.referenceDate}',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 12),
          _metrics(result),
          const SizedBox(height: 12),
          Text('Sumber: ${result.source}', style: AppTheme.bodySm),
          if (result.note.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(result.note, style: AppTheme.bodySm),
          ],
          const SizedBox(height: 8),
          Text(
            'Angka acuan kelompok usia, bukan resep atau '
            'target konsumsi individual.',
            style: AppTheme.bodySm,
          ),
        ]);
      },
    );
  }
}
