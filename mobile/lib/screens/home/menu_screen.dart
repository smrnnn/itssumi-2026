import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../models/demo_recipe.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/recipe_photo.dart';
import '../menu/menu_detail_screen.dart';

class MenuScreen extends StatefulWidget {
  final bool hasData;
  final ChildProfile? childData;
  final VoidCallback onAddData;
  const MenuScreen({
    super.key,
    required this.hasData,
    this.childData,
    required this.onAddData,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _main = true;
  String _mealTime = 'Semua waktu';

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
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.info_outline, size: 19, color: AppTheme.tertiary),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: AppTheme.bodySm.copyWith(
        color: AppTheme.onTertiaryFixed,
      ))),
    ]),
  );

  Widget _empty(String title, String message, {bool add = false}) => _card(
    Column(children: [
      const CircleAvatar(
        radius: 40, backgroundColor: AppTheme.surfaceContainer,
        child: Icon(Icons.restaurant_menu_rounded, size: 40, color: AppTheme.primary),
      ),
      const SizedBox(height: 16),
      Text(title, style: AppTheme.headlineMd, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(message, style: AppTheme.bodyMd, textAlign: TextAlign.center),
      if (add) ...[
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: widget.onAddData,
          icon: const Icon(Icons.add),
          label: const Text('Tambah data balita sekarang'),
        )),
      ],
    ]),
  );

  Widget _chip(String label, bool selected, VoidCallback tap) => ChoiceChip(
    label: Text(label), selected: selected,
    onSelected: (_) => tap(),
    selectedColor: AppTheme.primaryFixed,
    backgroundColor: Colors.white,
    labelStyle: AppTheme.labelMd.copyWith(
      color: selected ? AppTheme.primary : AppTheme.onSurfaceVariant,
    ),
    side: BorderSide(color: selected ? AppTheme.primary : AppTheme.outlineVariant),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  );

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    if (!widget.hasData || child == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
        children: [
          Text('Rekomendasi menu', style: AppTheme.headlineLgMobile),
          const SizedBox(height: 6),
          Text('Nutrisi si kecil sesuai usia dan catatan alergi.', style: AppTheme.bodyMd),
          const SizedBox(height: 18),
          _empty('Belum ada profil balita',
              'Tambahkan profil agar rekomendasi dapat disesuaikan dengan usia dan alergi yang dicatat.', add: true),
        ],
      );
    }

    final months = recipeAgeMonths(child.birthDate);
    final allergies = child.allergies.where((a) => !isNoAllergy(a)).toList();
    final keys = allergies.map(allergyKey).whereType<String>().toSet();
    final unknown = allergies.where((a) => allergyKey(a) == null).toList();
    final energy = months == null ? '-' :
    (CalculationHelper.calculateAKG(child.birthDate)['energi'] ?? '-');
    final eligible = months == null || unknown.isNotEmpty
        ? <DemoRecipe>[]
        : demoRecipes.where((recipe) =>
    months >= recipe.minAge && months <= recipe.maxAge &&
        !recipe.allergenKeys.any(keys.contains) &&
        recipe.isMain == _main &&
        (_mealTime == 'Semua waktu' || recipe.mealTime == _mealTime)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(radius: 29, backgroundColor: AppTheme.primaryFixed,
                child: Icon(Icons.child_care, color: AppTheme.primary, size: 30)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(child.name, style: AppTheme.headlineMd),
              const SizedBox(height: 4),
              Text('${months == null ? "Usia belum diketahui" : CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
                  style: AppTheme.bodySm),
              const SizedBox(height: 4),
              Text('Status gizi: belum dinilai', style: AppTheme.bodySm),
            ])),
          ]),
          const SizedBox(height: 14),
          Text(allergies.isEmpty ? 'Tidak ada alergi yang dicatat.'
              : 'Alergi tercatat: ${allergies.join(', ')}', style: AppTheme.bodyMd),
          const SizedBox(height: 6),
          Text(months == null ? 'Tanggal lahir tidak valid'
              : months < 6 ? 'Katalog MPASI belum tersedia untuk usia ini'
              : months < 12 ? 'Fase MPASI 6–11 bulan'
              : 'Fase makanan keluarga, tekstur disesuaikan', style: AppTheme.bodySm),
        ])),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _category('Menu utama', true)),
          const SizedBox(width: 8),
          Expanded(child: _category('Menu selingan', false)),
        ]),
        const SizedBox(height: 10),
        if (_main) Wrap(spacing: 8, runSpacing: 6, children: [
          for (final time in ['Semua waktu', 'Sarapan', 'Makan siang', 'Makan malam'])
            _chip(time, _mealTime == time, () => setState(() => _mealTime = time)),
        ]),
        const SizedBox(height: 16),
        _card(Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Target gizi harian', style: AppTheme.labelLg),
            Text(months == null ? '—' : '$energy kkal', style: AppTheme.headlineLgMobile),
            Text('Acuan AKG berdasarkan usia; bukan resep individual.', style: AppTheme.bodySm),
          ])),
          const SizedBox(width: 8),
          const Icon(Icons.monitor_heart_outlined, color: AppTheme.primary, size: 28),
        ])),
        const SizedBox(height: 16),
        Text('Pilihan menu', style: AppTheme.headlineMd),
        const SizedBox(height: 6),
        Text('Katalog contoh • belum diverifikasi ahli gizi', style: AppTheme.bodySm),
        const SizedBox(height: 12),
        if (unknown.isNotEmpty)
          _notice('Alergi ${unknown.join(', ')} belum dikenali oleh katalog demo. Rekomendasi ditahan sampai bahan dapat diperiksa.'),
        if (unknown.isNotEmpty) const SizedBox(height: 12),
        if (eligible.isEmpty)
          _empty('Belum ada menu yang sesuai',
              months == null ? 'Periksa tanggal lahir pada profil.'
                  : months < 6 || months > 83 ? 'Belum ada resep contoh untuk kelompok usia ini.'
                  : 'Tidak ada resep dalam kategori ini yang memenuhi penyaringan usia dan alergi yang tersedia.'),
        for (final recipe in eligible) ...[
          _recipeCard(recipe),
          const SizedBox(height: 14),
        ],
        _notice('Penyaringan bahan bukan jaminan bebas alergen. Periksa label bahan, kontaminasi silang, dan sesuaikan tekstur dengan kemampuan anak.'),
      ],
    );
  }

  Widget _category(String label, bool main) {
    final selected = _main == main;
    return SizedBox(
      child: OutlinedButton(
        onPressed: () => setState(() {
          _main = main;
          _mealTime = 'Semua waktu';
        }),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? AppTheme.primary : Colors.white,
          foregroundColor: selected ? Colors.white : AppTheme.primary,
          side: BorderSide(color: selected ? AppTheme.primary : AppTheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }

  Widget _recipeCard(DemoRecipe recipe) => _card(
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      RecipePhoto(recipe: recipe),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 6, children: [
        _tag(recipe.mealTime), _tag(recipe.ageLabel),
      ]),
      const SizedBox(height: 8),
      Text(recipe.name, style: AppTheme.headlineMd),
      const SizedBox(height: 5),
      Text('± ${recipe.minutes} menit · ${recipe.texture}', style: AppTheme.bodySm),
      const SizedBox(height: 8),
      Text(recipe.description, style: AppTheme.bodyMd),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: OutlinedButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(
          builder: (_) => MenuDetailScreen(menuName: recipe.name),
        )),
        child: const Text('Lihat resep & cara buat →'),
      )),
    ]),
  );

  Widget _tag(String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12)),
    child: Text(value, style: AppTheme.labelMd.copyWith(color: AppTheme.primary)),
  );
}
