import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../services/api_client.dart';
import '../../services/menu_api_service.dart';
import '../../widgets/menu_photo.dart';

class MenuDetailScreen extends StatefulWidget {
  final int menuId;
  final MenuApiService api;

  const MenuDetailScreen({super.key, required this.menuId, required this.api});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  final Set<int> _checked = <int>{};
  MenuDetail? _detail;
  bool _loading = true;
  String? _error;
  int? _status;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant MenuDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.menuId != widget.menuId || oldWidget.api != widget.api) {
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _detail = null;
      _error = null;
      _status = null;
      _checked.clear();
    });
    try {
      final result = await widget.api.getMenu(widget.menuId);
      if (!mounted || generation != _generation) return;
      setState(() {
        _detail = result;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _status = error.statusCode;
        _error = switch (_status) {
          401 => 'Sesi berakhir. Kembali lalu masuk kembali.',
          404 => 'Menu tidak tersedia atau telah ditarik dari publikasi.',
          _ => error.message,
        };
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = 'Gagal memuat detail menu.';
        _loading = false;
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

  Widget _tag(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: AppTheme.primaryFixed,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppTheme.primary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: AppTheme.labelMd.copyWith(color: AppTheme.primary),
          ),
        ),
      ],
    ),
  );

  String _nutrient(double? value, String unit) =>
      value == null ? '—' : '${formatMenuNumber(value)} $unit';

  Widget _nutrition(MenuItem menu) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kandungan gizi', style: AppTheme.headlineMd),
        const SizedBox(height: 6),
        Text(
          menu.portionGrams == null
              ? 'Ukuran porsi belum tersedia.'
              : 'Per porsi: ${formatMenuNumber(menu.portionGrams)} g',
          style: AppTheme.bodySm,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _tag(
              Icons.circle_outlined,
              'Energi: ${_nutrient(menu.energy, 'kkal')}',
            ),
            _tag(
              Icons.circle_outlined,
              'Protein: ${_nutrient(menu.protein, 'g')}',
            ),
            _tag(Icons.circle_outlined, 'Lemak: ${_nutrient(menu.fat, 'g')}'),
            _tag(
              Icons.circle_outlined,
              'Karbohidrat: ${_nutrient(menu.carbohydrate, 'g')}',
            ),
            _tag(Icons.circle_outlined, 'Serat: ${_nutrient(menu.fiber, 'g')}'),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Sumber: ${menu.nutritionSource ?? 'Belum tersedia'}',
          style: AppTheme.bodySm,
        ),
        const SizedBox(height: 5),
        Text(
          'Tanda — berarti data belum tersedia, bukan nol.',
          style: AppTheme.bodySm,
        ),
      ],
    ),
  );

  Widget _allergens(MenuDetail detail) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informasi alergen', style: AppTheme.headlineMd),
        const SizedBox(height: 10),
        if (detail.allergens.isEmpty)
          Text(
            'Tidak ada alergen yang tercatat pada menu ini.',
            style: AppTheme.bodyMd,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final allergen in detail.allergens)
                _tag(Icons.info_outline, allergen.name),
            ],
          ),
        const SizedBox(height: 10),
        Text(
          'Informasi ini bukan jaminan bebas alergen. Katalog belum dicocokkan dengan alergi anak.',
          style: AppTheme.bodySm,
        ),
      ],
    ),
  );

  Widget _ingredients(MenuDetail detail) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Bahan-bahan', style: AppTheme.headlineMd)),
            if (detail.ingredients.isNotEmpty)
              TextButton(
                onPressed: () => setState(() {
                  if (_checked.length == detail.ingredients.length) {
                    _checked.clear();
                  } else {
                    _checked.addAll(detail.ingredients.map((item) => item.id));
                  }
                }),
                child: Text(
                  _checked.length == detail.ingredients.length
                      ? 'Batal semua'
                      : 'Centang semua',
                ),
              ),
          ],
        ),
        if (detail.ingredients.isEmpty)
          Text('Daftar bahan belum tersedia.', style: AppTheme.bodySm)
        else ...[
          Text(
            '${_checked.length} dari ${detail.ingredients.length} bahan',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 8),
          for (final item in detail.ingredients)
            CheckboxListTile(
              value: _checked.contains(item.id),
              onChanged: (value) => setState(() {
                if (value == true) {
                  _checked.add(item.id);
                } else {
                  _checked.remove(item.id);
                }
              }),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppTheme.primary,
              title: Text(
                item.label,
                style: AppTheme.bodyMd.copyWith(
                  decoration: _checked.contains(item.id)
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
        ],
      ],
    ),
  );

  Widget _content(MenuDetail detail) {
    final menu = detail.menu;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MenuPhoto(
                menuId: menu.id,
                photoPath: menu.photoPath,
                api: widget.api,
                height: 190,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (menu.minutes != null)
                    _tag(Icons.schedule, '${menu.minutes} menit'),
                  _tag(Icons.child_care, menu.ageLabel),
                  _tag(
                    Icons.restaurant_menu,
                    menu.mealTime ??
                        (menu.isMain ? 'Menu utama' : 'Menu selingan'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(menu.name, style: AppTheme.headlineLgMobile),
              if (menu.description != null) ...[
                const SizedBox(height: 8),
                Text(menu.description!, style: AppTheme.bodyMd),
              ],
              if (menu.texture != null) ...[
                const SizedBox(height: 8),
                Text('Tekstur: ${menu.texture}', style: AppTheme.bodySm),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _nutrition(menu),
        const SizedBox(height: 16),
        _allergens(detail),
        const SizedBox(height: 16),
        _ingredients(detail),
        const SizedBox(height: 16),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cara memasak', style: AppTheme.headlineMd),
              const SizedBox(height: 12),
              Text(
                detail.instructions ?? 'Cara memasak belum tersedia.',
                style: AppTheme.bodyMd,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.tertiaryFixed,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'Resep katalog bukan penilaian atau rekomendasi individual untuk anak.',
            style: AppTheme.bodySm.copyWith(color: AppTheme.onTertiaryFixed),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ItsSumi', style: AppTheme.bodySm),
            Text('Detail menu & resep', style: AppTheme.headlineMd),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.outlineVariant),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : detail != null
          ? _content(detail)
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error ?? 'Detail menu belum tersedia.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    if (_status != 401 && _status != 404)
                      FilledButton(
                        onPressed: _load,
                        child: const Text('Coba lagi'),
                      )
                    else
                      FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Kembali'),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
