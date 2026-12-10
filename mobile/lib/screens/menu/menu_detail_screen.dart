import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/demo_recipe.dart';
import '../../widgets/recipe_photo.dart';

class MenuDetailScreen extends StatefulWidget {
  final String menuName;
  const MenuDetailScreen({super.key, required this.menuName});

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  final Set<int> _checked = <int>{};

  @override
  void didUpdateWidget(covariant MenuDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.menuName != widget.menuName) _checked.clear();
  }

  Widget _card(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.outlineVariant),
    ),
    child: child,
  );

  Widget _tag(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: AppTheme.primaryFixed,
        borderRadius: BorderRadius.circular(12)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: AppTheme.primary),
      const SizedBox(width: 5),
      Text(label, style: AppTheme.labelMd.copyWith(color: AppTheme.primary)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final recipe = DemoRecipe.find(widget.menuName);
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
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ItsSumi', style: AppTheme.bodySm),
          Text('Detail menu & resep', style: AppTheme.headlineMd),
        ]),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant)),
      ),
      body: recipe == null
          ? const Center(child: Text('Detail resep belum tersedia.'))
          : ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        children: [
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RecipePhoto(recipe: recipe, height: 190),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _tag(Icons.schedule, '± ${recipe.minutes} menit'),
              _tag(Icons.child_care, recipe.ageLabel),
              _tag(Icons.restaurant_menu, recipe.mealTime),
            ]),
            const SizedBox(height: 14),
            Text(recipe.name, style: AppTheme.headlineLgMobile),
            const SizedBox(height: 8),
            Text(recipe.description, style: AppTheme.bodyMd),
            const SizedBox(height: 8),
            Text(recipe.texture, style: AppTheme.bodySm),
          ])),
          const SizedBox(height: 16),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Kandungan gizi', style: AppTheme.headlineMd),
            const SizedBox(height: 6),
            Text('Per porsi — belum dihitung', style: AppTheme.bodySm),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final label in ['Kalori', 'Protein', 'Lemak', 'Karbohidrat'])
                _tag(Icons.circle_outlined, '$label: —'),
            ]),
            const SizedBox(height: 12),
            Text('Nilai gizi dan takaran resep demo belum diverifikasi. '
                'Tidak digunakan sebagai perhitungan asupan harian.', style: AppTheme.bodySm),
          ])),
          const SizedBox(height: 16),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Bahan-bahan', style: AppTheme.headlineMd)),
              TextButton(
                onPressed: () => setState(() {
                  if (_checked.length == recipe.ingredients.length) {
                    _checked.clear();
                  } else {
                    _checked.addAll(List<int>.generate(recipe.ingredients.length, (i) => i));
                  }
                }),
                child: Text(_checked.length == recipe.ingredients.length
                    ? 'Batal semua' : 'Centang semua'),
              ),
            ]),
            Text('${_checked.length} dari ${recipe.ingredients.length} bahan',
                style: AppTheme.bodySm),
            const SizedBox(height: 8),
            for (var i = 0; i < recipe.ingredients.length; i++)
              CheckboxListTile(
                value: _checked.contains(i),
                onChanged: (v) => setState(() {
                  if (v == true) { _checked.add(i); } else { _checked.remove(i); }
                }),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppTheme.primary,
                title: Text(recipe.ingredients[i], style: AppTheme.bodyMd.copyWith(
                  decoration: _checked.contains(i) ? TextDecoration.lineThrough : null,
                )),
              ),
          ])),
          const SizedBox(height: 16),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cara memasak', style: AppTheme.headlineMd),
            const SizedBox(height: 16),
            for (var i = 0; i < recipe.steps.length; i++) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(radius: 16, backgroundColor: AppTheme.primaryFixed,
                    child: Text('${i + 1}', style: AppTheme.labelLg.copyWith(color: AppTheme.primary))),
                const SizedBox(width: 12),
                Expanded(child: Text(recipe.steps[i], style: AppTheme.bodyMd)),
              ]),
              if (i < recipe.steps.length - 1) const SizedBox(height: 14),
            ],
          ])),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.tertiaryFixed,
                borderRadius: BorderRadius.circular(14)),
            child: Text('Contoh resep, bukan menu klinis. Periksa bahan dan label, '
                'hindari kontaminasi silang, sesuaikan tekstur serta porsi, dan dampingi anak saat makan.',
                style: AppTheme.bodySm.copyWith(color: AppTheme.onTertiaryFixed)),
          ),
        ],
      ),
    );
  }
}
