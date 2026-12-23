import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../models/recommendation_result.dart';
import '../../services/api_client.dart';
import '../../services/menu_api_service.dart';
import 'menu_detail_screen.dart';
import '../../widgets/menu_photo.dart';

class RecommendationScreen extends StatefulWidget {
  final int childId;
  final String childName;
  final MenuApiService api;

  const RecommendationScreen({
    super.key,
    required this.childId,
    required this.childName,
    required this.api,
  });

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  List<MenuAllergen>? _allergens;
  bool _confirmed = false;
  bool? _otherAllergy;
  bool? _concern;
  bool? _ready;
  bool _loading = true;
  bool _submitting = false;
  int _generation = 0;
  int? _status;
  String? _error;
  RecommendationResult? _result;

  bool get _busy => _loading || _submitting;
  bool get _canSubmit =>
      !_busy &&
      _status != 401 &&
      _allergens != null &&
      _confirmed &&
      _otherAllergy != null &&
      _concern != null &&
      _ready != null;

  @override
  void initState() {
    super.initState();
    _loadAllergies();
  }

  Future<void> _loadAllergies() async {
    if (_submitting) return;
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _allergens = null;
      _confirmed = false;
      _otherAllergy = null;
      _concern = null;
      _ready = null;
      _error = null;
      _status = null;
      _result = null;
    });
    try {
      final allergens = await widget.api.getChildAllergens(widget.childId);
      if (!mounted || generation != _generation) return;
      setState(() {
        _allergens = allergens;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _status = error.statusCode;
        _error = error.statusCode == 401
            ? 'Sesi berakhir. Kembali lalu masuk kembali.'
            : error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = 'Gagal memuat daftar alergi.';
        _loading = false;
      });
    }
  }

  void _changeAnswer(VoidCallback change) {
    if (_busy) return;
    setState(() {
      change();
      _result = null;
      _error = null;
      // Status sesi tidak dihapus oleh perubahan jawaban.
      if (_status != 401) {
        _status = null;
      }
    });
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final answers = RecommendationAnswers(
      allergyConfirmed: _confirmed,
      otherKnownAllergy: _otherAllergy!,
      clinicalConcern: _concern!,
      feedingReady: _ready!,
      allergenIds: _allergens!.map((item) => item.id).toList(),
    );

    setState(() {
      _submitting = true;
      _result = null;
      _status = null;
      _error = null;
    });

    try {
      final result = await widget.api.recommend(
        childId: widget.childId,
        answers: answers,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _submitting = false;
        if (result.status == 'konfirmasi_alergi') {
          _confirmed = false;
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _status = error.statusCode;
        _error = error.statusCode == 401
            ? 'Sesi berakhir. Kembali lalu masuk kembali.'
            : error.message;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat hasil rekomendasi. Coba kembali.';
        _submitting = false;
      });
    }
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

  Widget _notice(String text) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppTheme.tertiaryFixed,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: AppTheme.bodySm.copyWith(color: AppTheme.onTertiaryFixed),
    ),
  );

  Widget _question(
    String title,
    bool? value,
    ValueChanged<bool> change, {
    String yes = 'Ya',
    String no = 'Tidak',
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTheme.bodyMd),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: Text(yes),
              selected: value == true,
              selectedColor: AppTheme.primaryFixed,
              onSelected: _busy || _status == 401
                  ? null
                  : (_) => _changeAnswer(() => change(true)),
            ),
            ChoiceChip(
              label: Text(no),
              selected: value == false,
              selectedColor: AppTheme.primaryFixed,
              onSelected: _busy || _status == 401
                  ? null
                  : (_) => _changeAnswer(() => change(false)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _form(List<MenuAllergen> allergens) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Konfirmasi kondisi anak',
                style: AppTheme.headlineMd,
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang daftar alergi',
              onPressed: _busy ? null : _loadAllergies,
              icon: const Icon(Icons.refresh, color: AppTheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Alergi tercatat di server', style: AppTheme.labelLg),
        const SizedBox(height: 8),
        if (allergens.isEmpty)
          Text(
            'Tidak ada alergi yang tercatat. Ini tidak berarti anak pasti tidak memiliki alergi.',
            style: AppTheme.bodySm,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final item in allergens) Chip(label: Text(item.name)),
            ],
          ),
        const SizedBox(height: 6),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppTheme.primary,
          value: _confirmed,
          title: const Text(
            'Saya sudah memeriksa dan mengonfirmasi daftar alergi tersebut.',
          ),
          onChanged: _busy || _status == 401
              ? null
              : (value) => _changeAnswer(() => _confirmed = value == true),
        ),
        Text(
          'Jika daftar belum benar atau Anda belum yakin, jangan konfirmasi. Perbarui data alergi atau konsultasikan terlebih dahulu.',
          style: AppTheme.bodySm,
        ),
        _question(
          'Apakah ada alergi lain yang diketahui tetapi belum tercatat?',
          _otherAllergy,
          (value) => _otherAllergy = value,
        ),
        _question(
          'Apakah ada keluhan kesehatan atau kesulitan makan yang perlu ditinjau?',
          _concern,
          (value) => _concern = value,
          yes: 'Ya / belum yakin',
        ),
        _question(
          'Apakah anak sudah siap menerima makanan sesuai usia?',
          _ready,
          (value) => _ready = value,
          no: 'Belum / tidak yakin',
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: Text(_submitting ? 'Memeriksa...' : 'Cek rekomendasi'),
          ),
        ),
        if (!_canSubmit && !_busy && _status != 401) ...[
          const SizedBox(height: 8),
          Text(
            'Konfirmasi alergi dan jawab semua pertanyaan untuk melanjutkan.',
            style: AppTheme.bodySm,
          ),
        ],
      ],
    ),
  );

  String? _contributionLabel(String key) => switch (key.toLowerCase()) {
    'energi' || 'energi_kkal' || 'energy' => 'Energi',
    'protein' || 'protein_g' => 'Protein',
    'lemak' || 'lemak_g' || 'fat' => 'Lemak',
    'karbohidrat' || 'karbohidrat_g' || 'carbohydrate' => 'Karbohidrat',
    'serat' || 'serat_g' || 'fiber' => 'Serat',
    _ => null,
  };

  Widget _candidate(RecommendedMenu menu) {
    final contributions = <String, double?>{};
    for (final entry in menu.contributions.entries) {
      final label = _contributionLabel(entry.key);
      if (label != null) {
        contributions[label] = entry.value;
      }
    }

    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MenuPhoto(
            menuId: menu.id,
            photoPath: menu.photoPath,
            api: widget.api,
          ),
          const SizedBox(height: 12),
          Text(menu.name, style: AppTheme.headlineMd),
          const SizedBox(height: 6),
          Text(
            menu.type == 'utama' ? 'Menu utama' : 'Menu selingan',
            style: AppTheme.labelMd,
          ),
          const SizedBox(height: 6),
          Text('Tekstur: ${menu.texture}', style: AppTheme.bodyMd),
          const SizedBox(height: 6),
          Text(
            'Porsi tercatat: ${formatMenuNumber(menu.portionGrams)} g · Energi: ${formatMenuNumber(menu.energy)} kkal',
            style: AppTheme.bodySm,
          ),
          if (contributions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Kontribusi terhadap acuan AKG', style: AppTheme.labelLg),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final entry in contributions.entries)
                  Chip(
                    label: Text(
                      '${entry.key}: ${entry.value == null ? '—' : '${formatMenuNumber(entry.value)}%'}',
                    ),
                  ),
              ],
            ),
            Text(
              'Angka berasal dari perhitungan server, bukan target porsi individual.',
              style: AppTheme.bodySm,
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MenuDetailScreen(menuId: menu.id, api: widget.api),
                      ),
                    ),
              child: const Text('Periksa detail bahan dan resep'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultHeader(RecommendationResult result) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.hasCandidates
                ? 'Kandidat menu'
                : 'Rekomendasi belum tersedia',
            style: AppTheme.headlineMd,
          ),
          const SizedBox(height: 8),
          Text(
            'Usia menurut server: ${result.ageMonths} bulan',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 8),
          Text(result.reason, style: AppTheme.bodyMd),
          if (result.status == 'konfirmasi_alergi') ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _loadAllergies,
              child: const Text('Muat ulang daftar alergi'),
            ),
          ],
          const SizedBox(height: 10),
          Text(result.note, style: AppTheme.bodySm),
          if (result.hasCandidates) ...[
            const SizedBox(height: 8),
            Text(
              'Hasil sesuai kondisi pada saat pemeriksaan; lakukan pengecekan ulang jika data berubah.',
              style: AppTheme.bodySm,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allergens = _allergens;
    final result = _result;
    final error = _error;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text('Rekomendasi menu', style: AppTheme.headlineMd),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        children: [
          _card(
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.primaryFixed,
                  child: Icon(
                    Icons.child_care,
                    size: 30,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.childName, style: AppTheme.headlineMd),
                      const SizedBox(height: 4),
                      Text(
                        'Penyaringan menu berdasarkan profil anak.',
                        style: AppTheme.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          else if (allergens != null)
            _form(allergens)
          else if (error != null)
            _card(
              Column(
                children: [
                  Text(error, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _status == 401
                        ? () => Navigator.pop(context)
                        : _loadAllergies,
                    child: Text(_status == 401 ? 'Kembali' : 'Coba lagi'),
                  ),
                ],
              ),
            ),
          if (allergens != null && error != null) ...[
            const SizedBox(height: 12),
            _notice(error),
            if (_status == 401)
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali untuk login ulang'),
              ),
          ],
          if (_submitting) ...[
            const SizedBox(height: 18),
            const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: 16),
            _resultHeader(result),
            if (result.hasCandidates)
              for (final menu in result.menus) ...[
                const SizedBox(height: 12),
                _candidate(menu),
              ],
          ],
        ],
      ),
    );
  }
}
