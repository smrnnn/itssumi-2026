import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../utils/recipe_text.dart';
import '../../utils/portion_akg.dart';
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

  String? _type;
  bool _loading = true;
  bool _submitting = false;
  int _generation = 0;
  int? _status;
  String? _error;
  RecommendationResult? _result;

  bool get _busy => _loading || _submitting;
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
      _type = null;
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

  Future<void> _submit() async {
    if (_busy || _status == 401 || _allergens == null) {
      return;
    }
    // Only the explicit confirmation button invokes this request.
    final answers = RecommendationAnswers(
      allergyConfirmed: true,
      otherKnownAllergy: false,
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
      if (result.childId != widget.childId) {
        throw const FormatException();
      }
      setState(() {
        _result = result;
        _type = null;
        _submitting = false;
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
        _error = 'Gagal memuat rekomendasi. Coba kembali.';
        _submitting = false;
      });
    }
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

  Widget _form(List<MenuAllergen> allergens) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Alergi ${widget.childName}', style: AppTheme.headlineMd),
        const SizedBox(height: 10),
        Text(
          allergens.isEmpty
              ? 'Belum ada alergi tercatat.'
              : allergens.map((a) => a.name).join(', '),
          style: AppTheme.bodyMd,
        ),
        const SizedBox(height: 16),
        Text(
          'Daftar ini sudah benar dan tidak ada alergi lain yang diketahui?',
          style: AppTheme.bodyMd,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy || _status == 401 ? null : _submit,
          child: Text(_submitting ? 'Memuat…' : 'Ya, lihat rekomendasi'),
        ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Belum yakin, kembali'),
        ),
        Text(
          'Ubah alergi di Profil jika perlu.',
          textAlign: TextAlign.center,
          style: AppTheme.bodySm,
        ),
      ],
    ),
  );

  Widget _bar(String title, double amount, String unit, double? percent) {
    final fraction = portionBar(percent);
    final color = switch (title) {
      'Energi' => const Color(0xffdc850b),
      'Protein' => AppTheme.primary,
      'Lemak' => const Color(0xffc25439),
      'Karbohidrat' => const Color(0xff8055be),
      _ => const Color(0xff08866f),
    };
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: ExcludeSemantics(
        child: LinearProgressIndicator(
          value: fraction ?? 0.0,
          minHeight: 6,
          color: color,
          backgroundColor: AppTheme.primaryFixed,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(14) > 15;
          final label = Text(title, style: AppTheme.labelMd);
          final quantity = Text(
            '${formatMenuNumber(amount)} $unit',
            style: AppTheme.bodySm,
            textAlign: TextAlign.end,
          );
          final percentage = Text(
            portionPercent(percent),
            style: AppTheme.labelMd.copyWith(
              color: AppTheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.end,
          );
          final dot = Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 3,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        dot,
                        const SizedBox(width: 6),
                        Flexible(child: label),
                      ],
                    ),
                    quantity,
                    percentage,
                  ],
                ),
                if (fraction != null) ...[const SizedBox(height: 6), bar],
              ],
            );
          }
          return Row(
            children: [
              dot,
              const SizedBox(width: 6),
              Expanded(flex: 5, child: label),
              Expanded(flex: 4, child: quantity),
              const SizedBox(width: 9),
              Expanded(
                flex: 3,
                child: fraction == null ? const SizedBox() : bar,
              ),
              const SizedBox(width: 6),
              SizedBox(width: 60, child: percentage),
            ],
          );
        },
      ),
    );
  }

  Widget _candidate(RecommendedMenu menu) {
    final values = {
      for (final entry in menu.contributions.entries)
        portionLabel(entry.key): entry.value,
    };
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 84,
                child: FittedBox(
                  child: SizedBox.square(
                    dimension: 168,
                    child: MenuPhoto(
                      menuId: menu.id,
                      photoPath: menu.photoPath,
                      api: widget.api,
                      height: 168,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipeTitle(menu.name),
                      style: AppTheme.labelLg.copyWith(
                        color: AppTheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${menu.type == 'utama' ? 'Menu utama' : 'Selingan'} · ±${formatMenuNumber(menu.portionGrams)} g per porsi",
                      style: AppTheme.bodySm,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: AppTheme.outlineVariant),
          Text('Kontribusi per porsi terhadap AKG', style: AppTheme.labelLg),
          _bar('Energi', menu.energy, 'kkal', values['Energi']),
          _bar('Protein', menu.protein, 'g', values['Protein']),
          _bar('Lemak', menu.fat, 'g', values['Lemak']),
          _bar('Karbohidrat', menu.carbohydrate, 'g', values['Karbohidrat']),
          _bar('Serat', menu.fiber, 'g', values['Serat']),
          if ([
            'Energi',
            'Protein',
            'Lemak',
            'Karbohidrat',
            'Serat',
          ].any((k) => values[k] == null))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '— Persentase belum tersedia',
                style: AppTheme.bodySm,
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MenuDetailScreen(menuId: menu.id, api: widget.api),
              ),
            ),
            child: const Text('Lihat resep'),
          ),
        ],
      ),
    );
  }

  Widget _resultHeader(RecommendationResult result) {
    final types = result.menus.map((m) => m.type).toSet();
    final months = result.ageMonths;
    final age = [
      if (months >= 12) '${months ~/ 12} tahun',
      if (months < 12 || months % 12 != 0) '${months % 12} bulan',
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            gradient: const LinearGradient(
              colors: [Color(0xff3048ac), Color(0xff4965d5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Icon(Icons.child_care, color: AppTheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.childName,
                      style: AppTheme.headlineMd.copyWith(color: Colors.white),
                    ),
                    Text(
                      age,
                      style: AppTheme.bodySm.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _loadAllergies,
                child: const Text('Cek alergi'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (result.hasCandidates) ...[
          Text(
            'Periksa bahan dan alergen sebelum menyajikan.',
            style: AppTheme.bodySm,
          ),
          if (types.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 6,
                children: [
                  for (final type in <String?>[null, 'utama', 'selingan'])
                    ChoiceChip(
                      label: Text(
                        type == null
                            ? 'Semua'
                            : type == 'utama'
                            ? 'Utama'
                            : 'Selingan',
                      ),
                      selected: type == _type,
                      showCheckmark: false,
                      selectedColor: AppTheme.primaryFixed,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
            ),
        ] else
          _notice(result.reason),
      ],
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
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
        children: [
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          else if (allergens != null && result == null)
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
              for (final menu in result.menus.where(
                (m) => _type == null || m.type == _type,
              )) ...[const SizedBox(height: 12), _candidate(menu)],
          ],
        ],
      ),
    );
  }
}
