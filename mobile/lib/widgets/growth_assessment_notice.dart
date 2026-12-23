import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/child_profile.dart';
import '../models/nutrition_result.dart';
import '../services/api_client.dart';
import '../services/nutrition_api_service.dart';

/// Hanya menampilkan penilaian dari API; tidak menghitung kategori lokal.
class GrowthAssessmentNotice extends StatefulWidget {
  final ChildProfile? child;

  const GrowthAssessmentNotice({super.key, this.child});

  @override
  State<GrowthAssessmentNotice> createState() => _GrowthAssessmentNoticeState();
}

class _GrowthAssessmentNoticeState extends State<GrowthAssessmentNotice> {
  Future<AssessmentResult>? _future;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(covariant GrowthAssessmentNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child != widget.child) {
      _prepare();
    }
  }

  void _prepare() {
    final childId = widget.child?.id;
    final recordId = widget.child?.latestRecord?.id;
    _future = childId == null || recordId == null
        ? null
        : _load(childId, recordId);
  }

  Future<AssessmentResult> _load(int childId, int recordId) async {
    final api = await NutritionApiService.open();
    final response = await api.getAssessment(
      childId: childId,
      recordId: recordId,
    );
    return AssessmentResult.fromApi(
      response,
      expectedChildId: childId,
      expectedRecordId: recordId,
    );
  }

  Widget _panel(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Penilaian antropometri', style: AppTheme.headlineMd),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  String _error(Object? error) {
    if (error is ApiException) {
      if (error.statusCode == 422) {
        return 'Data pengukuran perlu diperiksa kembali.';
      }
      if (error.statusCode == 503) {
        return 'Referensi antropometri belum tersedia di server.';
      }
      return error.message;
    }
    return 'Hasil penilaian belum dapat dibaca.';
  }

  Widget _indexCard(ZScoreIndex item) {
    final review = item.needsVerification || item.incomplete;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: review ? AppTheme.tertiaryFixed : AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.label, style: AppTheme.labelLg),
          const SizedBox(height: 4),
          Text(
            'Z-score: ${item.zScore == null ? 'Tidak tersedia' : displayNutritionNumber(item.zScore!)}',
            style: AppTheme.bodyMd,
          ),
          const SizedBox(height: 4),
          Text(
            review ? 'Perlu verifikasi' : item.status!,
            style: AppTheme.labelLg,
          ),
          if (item.note != null && item.note!.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(item.note!, style: AppTheme.bodySm),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) {
      return _panel([
        Text(
          'Belum ada pengukuran yang dapat dinilai.',
          style: AppTheme.bodySm,
        ),
      ]);
    }
    return FutureBuilder<AssessmentResult>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _panel([
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text('Memuat hasil dari FastAPI...', style: AppTheme.bodySm),
          ]);
        }
        final assessment = snapshot.data;
        if (snapshot.hasError || assessment == null) {
          return _panel([
            Text(_error(snapshot.error), style: AppTheme.bodySm),
            TextButton(
              onPressed: () => setState(_prepare),
              child: const Text('Coba lagi'),
            ),
          ]);
        }

        return _panel([
          Text(
            'Pengukuran ${assessment.measurementDate} • '
            'usia saat diukur ${assessment.ageMonths} bulan',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 10),
          if (assessment.showVerification) ...[
            Text(
              'Hasil belum lengkap atau membutuhkan verifikasi.',
              style: AppTheme.labelLg,
            ),
            const SizedBox(height: 10),
          ],
          if (assessment.indices.isEmpty)
            Text(
              'Belum ada indeks yang dapat ditampilkan.',
              style: AppTheme.bodySm,
            ),
          ...assessment.indices.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _indexCard(item),
            ),
          ),
          Text('Metode: ${assessment.method}', style: AppTheme.bodySm),
          if (assessment.note.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(assessment.note, style: AppTheme.bodySm),
          ],
          const SizedBox(height: 8),
          Text(
            'Hasil aplikasi merupakan estimasi edukatif per indeks, '
            'bukan diagnosis. Data pengukuran dan hasil perlu ditinjau '
            'oleh tenaga kesehatan bila ada kekhawatiran.',
            style: AppTheme.bodySm,
          ),
        ]);
      },
    );
  }
}
