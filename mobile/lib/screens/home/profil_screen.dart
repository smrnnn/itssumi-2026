
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../toddler/update_growth_screen.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_assessment_notice.dart';

class ProfilScreen extends StatelessWidget {
  final bool hasData;
  final ChildProfile? childData;
  final Function(int) onSwitchTab;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;

  const ProfilScreen({
    super.key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  });

  static const Color _lavender = Color(0xFFEDF2FE);
  static const Color _cyan = Color(0xFFE6FAFF);
  static const Color _yellow = Color(0xFFFFF9DB);
  static const Color _green = Color(0xFFE8F6ED);
  static const Color _peach = Color(0xFFFFF0E4);

  @override
  Widget build(BuildContext context) {
    final child = childData;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      child: !hasData || child == null
          ? _buildEmptyProfile()
          : _buildProfile(context, child),
    );
  }

  // ==========================================
  // PROFIL TANPA DATA
  // ==========================================

  Widget _buildEmptyProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profil balita',
          style: AppTheme.headlineLgMobile,
        ),
        const SizedBox(height: 6),
        Text(
          'Kelola profil dan data gizi si kecil.',
          style: AppTheme.bodyMd.copyWith(
            color: AppTheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),

        _card(
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: _lavender,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 42,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Belum ada data balita',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              Text(
                'Tambahkan profil anak agar aplikasi dapat '
                    'menghitung kebutuhan gizi, memantau '
                    'pertumbuhan, dan menyaring rekomendasi '
                    'menu berdasarkan alergi.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMd.copyWith(
                  color: AppTheme.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),

              _primaryButton(
                label: 'Tambah profil balita pertama',
                icon: Icons.add_rounded,
                onPressed: onAddData,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '3 langkah mudah memulai',
                style: AppTheme.headlineMd,
              ),
              const SizedBox(height: 20),

              _step(
                1,
                'Isi identitas & usia',
                'Nama, tanggal lahir, dan jenis kelamin.',
              ),

              const SizedBox(height: 18),

              _step(
                2,
                'Data pengukuran terakhir',
                'Berat badan dan tinggi badan terbaru.',
              ),

              const SizedBox(height: 18),

              _step(
                3,
                'Pilih alergi makanan',
                'Tandai alergi untuk menyaring resep harian.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PROFIL DENGAN DATA
  // ==========================================

  Widget _buildProfile(
      BuildContext context,
      ChildProfile child,
      ) {
    final age = CalculationHelper.calculateAge(
      child.birthDate,
    );

    final akg = CalculationHelper.calculateAKG(
      child.birthDate,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildIdentity(child, age),

        const SizedBox(height: 16),

        GrowthAssessmentNotice(child: child),

        const SizedBox(height: 16),

        // STATUS GIZI TERAKHIR
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status gizi terakhir',
                style: AppTheme.headlineMd,
              ),
              const SizedBox(height: 6),
              Text(
                'Menunggu perhitungan Z-score',
                style: AppTheme.bodySm,
              ),
              const SizedBox(height: 16),

              _metricGrid([
                _metric(
                  'Berat badan',
                  '${child.weight} kg',
                  '',
                  _lavender,
                  Icons.monitor_weight_outlined,
                ),
                _metric(
                  'Tinggi badan',
                  '${child.height} cm',
                  '',
                  _cyan,
                  Icons.straighten,
                ),
                _metric(
                  'BB/U',
                  'Belum dinilai',
                  'Berat menurut usia',
                  _lavender,
                  null,
                ),
                _metric(
                  'TB/U',
                  'Belum dinilai',
                  'Tinggi menurut usia',
                  _lavender,
                  null,
                ),
                _metric(
                  'BB/TB',
                  'Belum dinilai',
                  'Berat menurut tinggi',
                  _lavender,
                  null,
                ),
                _metric(
                  'IMT/U',
                  'Belum dinilai',
                  'Indeks massa tubuh',
                  _lavender,
                  null,
                ),
              ]),

              const SizedBox(height: 16),

              _information(
                Icons.calendar_today_outlined,
                'Pengukuran terakhir: ${child.lastUpdated}',
              ),

              const SizedBox(height: 8),

              _information(
                Icons.info_outline_rounded,
                'Data diinput pengguna dan belum '
                    'diverifikasi petugas kesehatan.',
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // KEBUTUHAN GIZI HARIAN
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kebutuhan gizi harian (AKG)',
                style: AppTheme.headlineMd,
              ),
              const SizedBox(height: 6),
              Text(
                'Target nutrisi berdasarkan usia $age',
                style: AppTheme.bodySm,
              ),
              const SizedBox(height: 16),

              _metricGrid([
                _metric(
                  'Energi',
                  akg['energi'] ?? '-',
                  'kkal',
                  _yellow,
                  Icons.bolt_outlined,
                ),
                _metric(
                  'Protein',
                  akg['protein'] ?? '-',
                  'gram',
                  _lavender,
                  Icons.egg_outlined,
                ),
                _metric(
                  'Lemak',
                  akg['lemak'] ?? '-',
                  'gram',
                  _peach,
                  Icons.opacity,
                ),
                _metric(
                  'Karbohidrat',
                  akg['karbo'] ?? '-',
                  'gram',
                  _lavender,
                  Icons.rice_bowl_outlined,
                ),
                _metric(
                  'Serat',
                  akg['serat'] ?? '-',
                  'gram',
                  _green,
                  Icons.eco_outlined,
                ),
                _metric(
                  'Cairan',
                  akg['air'] ?? '-',
                  'ml',
                  _cyan,
                  Icons.water_drop_outlined,
                ),
              ]),

              const SizedBox(height: 12),

              Text(
                'AKG merupakan acuan kebutuhan gizi harian, '
                    'bukan hasil penilaian status gizi anak.',
                style: AppTheme.bodySm,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Aksi & fitur cepat',
          style: AppTheme.headlineMd,
        ),
        const SizedBox(height: 14),

        _primaryButton(
          label: 'Input data tumbuh kembang',
          icon: Icons.add_rounded,
          onPressed: () async {
            final result = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => const UpdateGrowthScreen(),
              ),
            );

            if (!context.mounted) return;

            if (result == true) {
              onDataUpdated();
            }
          },
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => onSwitchTab(1),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              backgroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              side: const BorderSide(
                color: AppTheme.outlineVariant,
              ),
              padding: const EdgeInsets.all(14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.restaurant_menu_rounded,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Rekomendasi menu khusus ${child.name}',
                    style: AppTheme.labelLg.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // KARTU IDENTITAS ANAK
  // ==========================================

  Widget _buildIdentity(
      ChildProfile child,
      String age,
      ) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: _lavender,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.child_care_rounded,
                  size: 42,
                  color: AppTheme.primary,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: AppTheme.headlineMd,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$age • ${child.gender}',
                      style: AppTheme.bodySm,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lahir ${child.birthDate}',
                      style: AppTheme.bodySm,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _yellow,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Status gizi belum dinilai',
                        style: AppTheme.labelMd.copyWith(
                          color: const Color(0xFF745A15),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: child.allergies.isEmpty
                  ? _lavender
                  : AppTheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      child.allergies.isEmpty
                          ? Icons.info_outline
                          : Icons.warning_amber_rounded,
                      color: child.allergies.isEmpty
                          ? AppTheme.primary
                          : AppTheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Alergi makanan tercatat',
                        style: AppTheme.labelLg.copyWith(
                          fontWeight: FontWeight.w700,
                          color: child.allergies.isEmpty
                              ? AppTheme.primary
                              : AppTheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (child.allergies.isEmpty)
                  Text(
                    'Tidak ada alergi yang dicatat.',
                    style: AppTheme.bodySm,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: child.allergies.map((allergy) {
                      return Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Text(
                          allergy,
                          style: AppTheme.labelMd.copyWith(
                            color: AppTheme.onErrorContainer,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KOMPONEN UI
  // ==========================================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.outlineVariant,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.onSurface.withValues(
              alpha: 0.035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _step(
      int number,
      String title,
      String description,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _lavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$number',
            style: AppTheme.labelLg.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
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
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(description, style: AppTheme.bodySm),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width < 260 ? 1 : 2;
        final itemWidth =
            (width - (columns - 1) * 10) / columns;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: children.map((child) {
            return SizedBox(
              width: itemWidth,
              child: child,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _metric(
      String label,
      String value,
      String description,
      Color color,
      IconData? icon,
      ) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 105,
      ),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 21,
              color: AppTheme.primary,
            ),
            const SizedBox(height: 8),
          ],

          Text(
            label,
            style: AppTheme.labelMd,
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: AppTheme.labelLg.copyWith(
              fontSize: value.length > 12 ? 14 : 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              description,
              style: AppTheme.bodySm,
            ),
          ],
        ],
      ),
    );
  }

  Widget _information(
      IconData icon,
      String message,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppTheme.primary,
          size: 17,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: AppTheme.bodySm,
          ),
        ),
      ],
    );
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 21),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTheme.labelLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
