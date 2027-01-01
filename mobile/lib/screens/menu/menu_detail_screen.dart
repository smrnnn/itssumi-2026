import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../utils/recipe_text.dart';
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
  int _tab = 0;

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
      _tab = 0;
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
    padding: const EdgeInsets.all(14),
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

  Widget _nutrition(MenuItem menu) {
    final rows = [
      ('Energi', _nutrient(menu.energy, 'kkal')),
      ('Protein', _nutrient(menu.protein, 'g')),
      ('Lemak', _nutrient(menu.fat, 'g')),
      ('Karbohidrat', _nutrient(menu.carbohydrate, 'g')),
      ('Serat', _nutrient(menu.fiber, 'g')),
    ];
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gizi per porsi', style: AppTheme.headlineMd),
          if (menu.portionGrams != null)
            Text(
              'Berat sekitar ${formatMenuNumber(menu.portionGrams)} g',
              style: AppTheme.bodySm,
            ),
          const SizedBox(height: 10),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: AppTheme.bodyMd)),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(value, style: AppTheme.labelLg),
                    ),
                  ),
                ],
              ),
            ),
          if (rows.any((r) => r.$2 == '—'))
            Text('— Data belum tersedia', style: AppTheme.bodySm),
        ],
      ),
    );
  }

  Widget _ingredients(MenuDetail detail) {
    final items = detail.ingredients;
    final count = recipeYield(detail.menu.description, detail.instructions);
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bahan-bahan', style: AppTheme.headlineMd),
          if (count != null) ...[
            const SizedBox(height: 5),
            Text(
              'Takaran untuk $count porsi',
              style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
            ),
          ],
          if (items.isEmpty)
            Text('Bahan belum tersedia.', style: AppTheme.bodySm)
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_checked.length} dari ${items.length} siap',
                    style: AppTheme.bodySm,
                  ),
                ),
                Flexible(
                  child: TextButton(
                    onPressed: () => setState(() {
                      if (_checked.length == items.length) {
                        _checked.clear();
                      } else {
                        _checked.addAll(items.map((i) => i.id));
                      }
                    }),
                    child: Text(
                      _checked.length == items.length
                          ? 'Batalkan'
                          : 'Pilih semua',
                    ),
                  ),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 4,
                value: _checked.length / items.length,
                color: AppTheme.primary,
                backgroundColor: AppTheme.primaryFixed,
              ),
            ),
            const SizedBox(height: 6),
            for (final item in items) ...[
              if (item != items.first)
                const Divider(height: 1, color: AppTheme.outlineVariant),
              _ingredient(item),
            ],
          ],
        ],
      ),
    );
  }

  Widget _ingredient(MenuIngredient item) {
    final checked = _checked.contains(item.id);
    final amount = [
      if (item.quantity != null) formatMenuNumber(item.quantity),
      if (item.unit != null) item.unit == 'gram' ? 'g' : item.unit!,
    ].join(' ');
    void toggle() => setState(() {
      if (checked) {
        _checked.remove(item.id);
      } else {
        _checked.add(item.id);
      }
    });
    final name = Text(
      item.name,
      style: AppTheme.bodyMd.copyWith(
        height: 1.4,
        color: checked ? AppTheme.onSurfaceVariant : AppTheme.onSurface,
        decoration: checked ? TextDecoration.lineThrough : null,
      ),
    );
    final measure = Text(
      amount,
      style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
    );
    return Semantics(
      checked: checked,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: toggle,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(
                    checked
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 21,
                    color: checked ? AppTheme.primary : AppTheme.outline,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        if (amount.isEmpty) {
                          return name;
                        }
                        if (c.maxWidth < 220 ||
                            MediaQuery.textScalerOf(context).scale(14) > 17 ||
                            amount.length > 12) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              name,
                              const SizedBox(height: 3),
                              measure,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: name),
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: c.maxWidth * .4,
                              ),
                              child: measure,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _steps(MenuDetail detail) {
    final steps = recipeSteps(detail.instructions);
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cara memasak', style: AppTheme.headlineMd),
          if (steps.isEmpty)
            Text('Cara memasak belum tersedia.', style: AppTheme.bodySm),
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryFixed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        step,
                        style: AppTheme.bodyMd.copyWith(height: 1.55),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _allergy(MenuDetail detail) {
    final names = detail.allergens.map((x) => x.name).join(', ');
    final warning = switch (recipeTitle(detail.menu.name)) {
      'Nasi Beras Merah dengan Ayam dan Sayuran' =>
        'Periksa label kaldu, minyak semprot, dan bumbu.',
      'Nasi Kacang Tunggak dan Sayuran' =>
        'Periksa seledri, kaldu, dan bumbu kemasan.',
      'Roti Mini Isi Salad Telur' =>
        'Juga mengandung mustard dan seledri. Periksa label roti dan mayones.',
      'Panekuk Panggang dengan Pir Berbumbu' =>
        'Periksa premiks untuk susu, telur, dan kedelai.',
      _ => 'Periksa semua bahan dan label kemasan.',
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.tertiaryFixed,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: AppTheme.onTertiaryFixed,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  names.isEmpty
                      ? 'Alergen belum tercatat'
                      : 'Alergen tercatat: $names',
                  style: AppTheme.labelLg.copyWith(
                    color: AppTheme.onTertiaryFixed,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Daftar bisa belum lengkap. $warning',
                  style: AppTheme.bodySm.copyWith(
                    height: 1.45,
                    color: AppTheme.onTertiaryFixed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(int index, String label) {
    final selected = _tab == index;
    return Expanded(
      child: Semantics(
        selected: selected,
        child: OutlinedButton(
          onPressed: () => setState(() => _tab = index),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            backgroundColor: selected ? AppTheme.primary : Colors.white,
            foregroundColor: selected ? Colors.white : AppTheme.onSurface,
            side: BorderSide(
              color: selected ? AppTheme.primary : AppTheme.outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }

  Widget _summary(MenuItem menu) {
    final photo = SizedBox.square(
      dimension: 92,
      child: FittedBox(
        child: SizedBox.square(
          dimension: 184,
          child: MenuPhoto(
            menuId: menu.id,
            photoPath: menu.photoPath,
            api: widget.api,
            height: 184,
          ),
        ),
      ),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          recipeTitle(menu.name),
          style: AppTheme.headlineMd.copyWith(fontSize: 17, height: 1.3),
        ),
        if (menu.energy != null) ...[
          const SizedBox(height: 7),
          Text(
            '${formatMenuNumber(menu.energy)} kkal per porsi',
            style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
          ),
        ],
        if (menu.portionGrams != null) ...[
          const SizedBox(height: 3),
          Text(
            '±${formatMenuNumber(menu.portionGrams)} g per porsi',
            style: AppTheme.bodySm,
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 244 ||
            MediaQuery.textScalerOf(context).scale(16) > 22) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [photo, const SizedBox(height: 10), info],
          );
        }
        return Row(
          children: [
            photo,
            const SizedBox(width: 12),
            Expanded(child: info),
          ],
        );
      },
    );
  }

  Widget _content(MenuDetail detail) {
    final menu = detail.menu;
    final intro = recipeIntro(menu);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
      children: [
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summary(menu),
              const SizedBox(height: 7),
              Text(
                intro,
                style: AppTheme.bodyMd.copyWith(
                  height: 1.5,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _tag(Icons.child_care, menu.ageLabel),
                  if (menu.minutes != null)
                    _tag(Icons.schedule, '${menu.minutes} menit'),
                  _tag(
                    Icons.restaurant_menu,
                    menu.mealTime ??
                        (menu.isMain ? 'Menu utama' : 'Menu selingan'),
                  ),
                  if (menu.texture != null)
                    _tag(Icons.restaurant_outlined, 'Tekstur ${menu.texture}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _allergy(detail),
        const SizedBox(height: 14),
        Row(
          children: [
            _tabButton(0, 'Bahan'),
            const SizedBox(width: 6),
            _tabButton(1, 'Cara masak'),
            const SizedBox(width: 6),
            _tabButton(2, 'Gizi'),
          ],
        ),
        const SizedBox(height: 12),
        switch (_tab) {
          0 => _ingredients(detail),
          1 => _steps(detail),
          _ => _nutrition(menu),
        },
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
        title: Text('Detail resep', style: AppTheme.headlineMd),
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
