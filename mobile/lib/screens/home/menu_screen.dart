import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../menu/menu_detail_screen.dart';

// Data contoh untuk pengembangan UI. Nantinya diganti data API Laravel.
class _DemoMenu {
  final String name;
  final String mealTime;
  final String tag;
  final String nutrition;
  final String description;
  final bool isMain;
  final int minAgeMonths;
  final int maxAgeMonths;
  final Set<String> allergens;

  const _DemoMenu({
    required this.name,
    required this.mealTime,
    required this.tag,
    required this.nutrition,
    required this.description,
    required this.isMain,
    required this.minAgeMonths,
    required this.maxAgeMonths,
    required this.allergens,
  });
}

const List<_DemoMenu> _demoMenus = [
  _DemoMenu(
    name: 'Bubur Ayam Wortel',
    mealTime: 'Menu Utama',
    tag: 'Contoh MP-ASI',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Contoh bubur bertekstur yang perlu disesuaikan dengan kemampuan makan anak.',
    isMain: true,
    minAgeMonths: 6,
    maxAgeMonths: 11,
    allergens: {},
  ),
  _DemoMenu(
    name: 'Puree Pisang Alpukat',
    mealTime: 'Selingan',
    tag: 'Contoh MP-ASI',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Contoh menu selingan dengan tekstur yang disesuaikan usia.',
    isMain: false,
    minAgeMonths: 6,
    maxAgeMonths: 11,
    allergens: {},
  ),
  _DemoMenu(
    name: 'Nasi Tim Ayam Brokoli',
    mealTime: 'Menu Utama',
    tag: 'Contoh Resep',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Nasi tim dengan ayam dan sayuran. Bahan harus dicek sebelum disajikan.',
    isMain: true,
    minAgeMonths: 12,
    maxAgeMonths: 83,
    allergens: {},
  ),
  _DemoMenu(
    name: 'Sup Ikan Kuah Bening',
    mealTime: 'Menu Utama',
    tag: 'Mengandung Ikan',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Sup ikan dan sayur. Pastikan ikan matang dan tidak mengandung duri.',
    isMain: true,
    minAgeMonths: 12,
    maxAgeMonths: 83,
    allergens: {'ikan/seafood'},
  ),
  _DemoMenu(
    name: 'Puding Susu Buah',
    mealTime: 'Selingan',
    tag: 'Mengandung Susu',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Contoh menu selingan berbahan susu dan buah.',
    isMain: false,
    minAgeMonths: 12,
    maxAgeMonths: 83,
    allergens: {'susu sapi'},
  ),
  _DemoMenu(
    name: 'Potongan Pepaya Matang',
    mealTime: 'Selingan',
    tag: 'Contoh Resep',
    nutrition: 'Data gizi belum diverifikasi',
    description: 'Potongan buah dengan ukuran dan tekstur sesuai kemampuan anak.',
    isMain: false,
    minAgeMonths: 12,
    maxAgeMonths: 83,
    allergens: {},
  ),
];

class MenuScreen extends StatefulWidget {
  final bool hasData;
  final ChildProfile? childData;
  final VoidCallback onAddData;

  const MenuScreen({
    super.key,
    required this.hasData,
    required this.childData,
    required this.onAddData,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _isMenuUtama = true;

  DateTime? _parseBirthDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length != 3) return null;
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      final result = DateTime(year, month, day);
      if (result.day != day || result.month != month || result.year != year) {
        return null;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  int? _ageInMonths(String value) {
    final birthDate = _parseBirthDate(value);
    if (birthDate == null) return null;
    final now = DateTime.now();
    if (birthDate.isAfter(now)) return null;
    var months = (now.year - birthDate.year) * 12 + now.month - birthDate.month;
    if (now.day < birthDate.day) months--;
    return months;
  }

  String _ageLabel(int months) {
    final years = months ~/ 12;
    final remaining = months % 12;
    if (years == 0) return '$months bln';
    return '$years thn $remaining bln';
  }

  String _phaseLabel(int months) {
    if (months < 6) return 'ASI eksklusif (0–5 bulan)';
    if (months < 12) return 'Fase MP-ASI (6–11 bulan)';
    if (months < 48) return 'Fase makanan keluarga (1–3 tahun)';
    return 'Fase makanan keluarga (4–6 tahun)';
  }

  Set<String> _allergyKeys(ChildProfile child) => child.allergies
      .map((value) => value.trim().toLowerCase())
      .where((value) => value.isNotEmpty && value != 'tidak ada')
      .toSet();

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    if (!widget.hasData || child == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.restaurant_menu, size: 80, color: AppTheme.primary),
              const SizedBox(height: 16),
              Text('Belum Ada Profil Balita', style: AppTheme.headlineMd),
              const SizedBox(height: 8),
              Text('Silakan tambah data balita terlebih dahulu.',
                  textAlign: TextAlign.center, style: AppTheme.bodyMd),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: widget.onAddData, child: const Text('Tambah Data Balita')),
            ],
          ),
        ),
      );
    }

    final ageMonths = _ageInMonths(child.birthDate);
    final allergies = _allergyKeys(child);
    final filteredMenus = ageMonths == null
        ? <_DemoMenu>[]
        : _demoMenus.where((menu) {
      return menu.isMain == _isMenuUtama &&
          ageMonths >= menu.minAgeMonths &&
          ageMonths <= menu.maxAgeMonths &&
          menu.allergens.intersection(allergies).isEmpty;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppTheme.primaryFixed,
                      child: Icon(Icons.face, color: AppTheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(child.name,
                                  style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                              if (ageMonths != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(_ageLabel(ageMonths),
                                      style: AppTheme.labelMd.copyWith(fontSize: 10)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(ageMonths == null ? 'Tanggal lahir tidak valid' : _phaseLabel(ageMonths),
                              style: AppTheme.bodySm),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.verified_user_outlined, color: AppTheme.primary, size: 17),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        allergies.isEmpty
                            ? 'Alergi tercatat: Tidak ada'
                            : 'Alergi tercatat: ${child.allergies.where((a) => a.toLowerCase() != 'tidak ada').join(', ')}',
                        style: AppTheme.bodySm.copyWith(
                            color: AppTheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _tabButton('Menu Utama', Icons.restaurant, true),
                _tabButton('Selingan', Icons.bakery_dining, false),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Pilihan Menu untuk Si Kecil',
              style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Daftar di bawah masih contoh untuk pengembangan tampilan.',
              style: AppTheme.bodySm),
          const SizedBox(height: 12),
          if (ageMonths == null)
            _infoBox('Tanggal lahir pada profil tidak valid. Perbaiki profil anak terlebih dahulu.')
          else if (ageMonths < 6)
            _infoBox('Usia 0–5 bulan: tidak ada rekomendasi MP-ASI. Ikuti anjuran ASI eksklusif.')
          else if (ageMonths > 83)
              _infoBox('Usia anak berada di luar kelompok usia yang didukung dalam PRD (0–6 tahun).')
            else if (filteredMenus.isEmpty)
                _infoBox('Belum ada contoh menu yang sesuai dengan usia dan alergi tercatat.')
              else
                ...filteredMenus.map(_buildMenuCard),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _tabButton(String title, IconData icon, bool isMain) {
    final selected = _isMenuUtama == isMain;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _isMenuUtama = isMain),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? AppTheme.primary : AppTheme.outline),
              const SizedBox(width: 5),
              Flexible(
                child: Text(title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.labelMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: selected ? AppTheme.onSurface : AppTheme.outline,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBox(String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(message, style: AppTheme.bodyMd),
  );

  Widget _buildMenuCard(_DemoMenu menu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              color: AppTheme.surfaceContainerHigh,
            ),
            child: const Center(child: Icon(Icons.image, size: 50, color: AppTheme.outline)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _chip(menu.mealTime, AppTheme.primary, Colors.white),
                    _chip(menu.tag, AppTheme.tertiaryFixed, AppTheme.onTertiaryFixed),
                  ],
                ),
                const SizedBox(height: 12),
                Text(menu.name, style: AppTheme.headlineMd.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(menu.description, style: AppTheme.bodySm),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(menu.nutrition,
                      style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Halaman detail lama masih memakai contoh resep statis.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MenuDetailScreen(menuName: menu.name),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Lihat Resep & Cara Buat',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Text(label, style: AppTheme.labelMd.copyWith(color: fg, fontSize: 10)),
  );
}
