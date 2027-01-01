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

  void _info(AkgResult result) {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Angka Kecukupan Gizi'),
        content: Text(
          'Acuan untuk kelompok usia ${result.category}. '
          'Angka ini tidak menunjukkan jumlah makanan yang sudah dikonsumsi anak.'
          '\n\nUsia anak ${result.ageMonths} bulan pada ${result.referenceDate}.'
          '\n\n${result.source}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _content(AkgResult result) {
    final rows = [
      (
        'Energi',
        result.energy,
        'kkal',
        Icons.bolt_rounded,
        const Color(0xff9b640e),
      ),
      ('Protein', result.protein, 'g', Icons.egg_outlined, AppTheme.primary),
      ('Lemak', result.fat, 'g', Icons.opacity, const Color(0xffba5621)),
      (
        'Karbohidrat',
        result.carbohydrate,
        'g',
        Icons.rice_bowl_outlined,
        AppTheme.primary,
      ),
      ('Serat', result.fiber, 'g', Icons.eco_outlined, AppTheme.success),
      (
        'Cairan',
        result.water,
        'ml',
        Icons.water_drop_outlined,
        const Color(0xff027d96),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Acuan gizi harian', style: AppTheme.headlineMd),
                  const SizedBox(height: 3),
                  Text('AKG usia ${result.category}', style: AppTheme.bodySm),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _info(result),
              tooltip: 'Tentang AKG dan sumber',
              icon: const Icon(
                Icons.info_outline_rounded,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1, color: AppTheme.surfaceContainer),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: row.$5.withAlpha(22),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(row.$4, size: 17, color: row.$5),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final label = Text(row.$1, style: AppTheme.bodyMd);
                      final number = Text(
                        "${displayNutritionNumber(row.$2).replaceAll('.', ',')} ${row.$3}",
                        style: AppTheme.labelLg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      );
                      if (box.maxWidth <
                          MediaQuery.textScalerOf(context).scale(182)) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [label, number],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: label),
                          number,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: future == null
          ? Text('Profil anak belum tersedia.', style: AppTheme.bodySm)
          : FutureBuilder<AkgResult>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator();
                }
                final result = snapshot.data;
                if (snapshot.hasError || result == null) {
                  final error = snapshot.error;
                  return Column(
                    children: [
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Acuan gizi belum dapat dimuat.',
                        style: AppTheme.bodySm,
                      ),
                      TextButton(
                        onPressed: () => setState(_prepare),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  );
                }
                return _content(result);
              },
            ),
    );
  }
}
