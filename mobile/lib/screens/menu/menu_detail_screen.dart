import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MenuDetailScreen extends StatefulWidget {
  final String menuName;
  const MenuDetailScreen({Key? key, required this.menuName}) : super(key: key);

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  final List<bool> _ingredientChecked = List.generate(7, (index) => false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Detail Menu & Resep", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Hero
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: Icon(Icons.image, size: 80, color: AppTheme.outline)),
            ),
            const SizedBox(height: 16),

            // Tag Waktu & Usia
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTag(Icons.timer, "25 Menit", const Color(0xFF98E2FD), const Color(0xFF00667E)),
                _buildTag(Icons.restaurant, "2-3 Porsi", AppTheme.surfaceContainer, AppTheme.onSurfaceVariant),
                _buildTag(Icons.health_and_safety, "Bebas Alergen", AppTheme.primaryFixed, AppTheme.onPrimaryFixedVariant),
              ],
            ),
            const SizedBox(height: 16),

            // Judul & Deskripsi
            Text(widget.menuName, style: AppTheme.headlineLgMobile),
            const SizedBox(height: 8),
            Text(
              "Menu bergizi lengkap dengan tekstur lembut yang mudah dicerna balita. Kaya asam lemak Omega-3 untuk perkembangan kecerdasan otak si kecil, serta protein hewani ganda untuk optimasi penambahan berat badan.",
              style: AppTheme.bodyMd.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            // Kandungan Gizi (Bento Grid)
            Text("Kandungan Gizi", style: AppTheme.headlineMd.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildNutrisiCard("Kalori", "260", "kkal", Icons.bolt, AppTheme.tertiaryFixed),
                _buildNutrisiCard("Protein", "13", "gram", Icons.fitness_center, AppTheme.primaryFixed),
                _buildNutrisiCard("Lemak Baik", "8", "gram", Icons.psychology, const Color(0xFFB7EAFF)),
                _buildNutrisiCard("Karbohidrat", "28", "gram", Icons.grain, AppTheme.surfaceContainerHigh),
              ],
            ),
            const SizedBox(height: 24),

            // Bahan-bahan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Bahan-Bahan", style: AppTheme.headlineMd.copyWith(fontSize: 18)),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      bool allChecked = _ingredientChecked.every((element) => element);
                      for (int i = 0; i < _ingredientChecked.length; i++) {
                        _ingredientChecked[i] = !allChecked;
                      }
                    });
                  },
                  child: Text("Centang Semua", style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _buildIngredientRow(0, "100 gram Beras putih", "Cuci bersih, aron lembut"),
                  _buildIngredientRow(1, "50 gram Fillet salmon segar", "Cincang halus tanpa duri"),
                  _buildIngredientRow(2, "40 gram Daging dada ayam giling", "Pilih dada ayam tanpa lemak"),
                  _buildIngredientRow(3, "1/2 buah Wortel manis", "Parut halus atau potong dadu"),
                  _buildIngredientRow(4, "2 kuntum Brokoli hijau", "Rendam air garam, cincang lembut"),
                  _buildIngredientRow(5, "350 ml Kaldu ayam alami", "Rebusan tulang ayam murni"),
                  _buildIngredientRow(6, "1 sdt Minyak wijen", "Lemak tambahan untuk aroma"),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Cara Memasak
            Text("Cara Memasak", style: AppTheme.headlineMd.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            _buildStepCard(1, "Tumis Aromatik", "Panaskan sedikit butter pada teflon. Tumis daging ayam giling dan salmon hingga berubah warna dan mengeluarkan aroma wangi."),
            _buildStepCard(2, "Masak Beras & Kaldu", "Masukkan beras bersama kuah kaldu ayam. Masak dengan api kecil sambil diaduk perlahan hingga beras melunak."),
            _buildStepCard(3, "Tambahkan Sayuran", "Masukkan parutan wortel dan cincangan brokoli di 7 menit terakhir proses memasak agar vitaminnya tidak rusak."),
            _buildStepCard(4, "Kukus Sempurna", "Pindahkan adonan ke wadah tahan panas. Kukus selama 15 menit hingga tekstur nasi tim benar-benar empuk."),
            _buildStepCard(5, "Sajikan Hangat", "Angin-anginkan sejenak hingga bersuhu hangat kuku. Sajikan ke dalam mangkuk favorit si kecil."),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(text, style: AppTheme.labelMd.copyWith(color: textColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildNutrisiCard(String title, String value, String unit, IconData icon, Color iconBg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTheme.labelMd.copyWith(fontSize: 11)),
              Icon(icon, size: 16, color: AppTheme.onSurfaceVariant),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: AppTheme.headlineMd),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: Text(unit, style: AppTheme.labelMd.copyWith(fontSize: 10)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildIngredientRow(int index, String title, String subtitle) {
    return InkWell(
      onTap: () => setState(() => _ingredientChecked[index] = !_ingredientChecked[index]),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24, height: 24,
              child: Checkbox(
                value: _ingredientChecked[index],
                onChanged: (val) => setState(() => _ingredientChecked[index] = val!),
                activeColor: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.labelLg.copyWith(
                      decoration: _ingredientChecked[index] ? TextDecoration.lineThrough : null,
                      color: _ingredientChecked[index] ? AppTheme.outline : AppTheme.onSurface,
                    ),
                  ),
                  Text(subtitle, style: AppTheme.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(int step, String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16, backgroundColor: AppTheme.primaryFixed,
            child: Text("$step", style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(desc, style: AppTheme.bodySm),
              ],
            ),
          )
        ],
      ),
    );
  }
}