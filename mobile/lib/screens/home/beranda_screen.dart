import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../toddler/update_growth_screen.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';

class BerandaScreen extends StatelessWidget {
  final bool hasData;
  final ChildProfile? childData;
  final Function(int) onSwitchTab;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;

  const BerandaScreen({
    super.key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final child = childData;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Halo, Bunda/Ayah!', style: AppTheme.headlineLgMobile),
          const SizedBox(height: 6),
          Text(
            hasData && child != null
                ? 'Pantau pertumbuhan dan pilih menu anak.'
                : 'Lengkapi data balita untuk memulai.',
            style: AppTheme.bodySm,
          ),
          const SizedBox(height: 18),
          if (hasData && child != null)
            ..._withData(context, child)
          else
            ..._emptyContent(),
        ],
      ),
    );
  }

  List<Widget> _emptyContent() {
    return [
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Data balita belum tersedia', style: AppTheme.headlineMd),
            const SizedBox(height: 8),
            Text(
              'Isi usia, berat, tinggi, dan alergi untuk mendapatkan rekomendasi menu.',
              style: AppTheme.bodyMd.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddData,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah data balita'),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _withData(BuildContext context, ChildProfile child) {
    return [
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryFixed,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.child_care_rounded,
                    size: 36,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(child.name, style: AppTheme.headlineMd),
                      const SizedBox(height: 4),
                      Text(
                        '${CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
                        style: AppTheme.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Berat badan',
                    '${child.weight} kg',
                    Icons.monitor_weight_outlined,
                    AppTheme.primaryFixed,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metric(
                    'Tinggi badan',
                    '${child.height} cm',
                    Icons.straighten_rounded,
                    AppTheme.cyanSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pengukuran terakhir: ${child.lastUpdated}',
                      style: AppTheme.bodySm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text('Aksi cepat', style: AppTheme.headlineMd),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _action(
              icon: Icons.straighten_rounded,
              label: 'Catat pengukuran',
              onTap: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const UpdateGrowthScreen()),
                );
                if (result == true && context.mounted) {
                  onDataUpdated();
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _action(
              icon: Icons.restaurant_menu_rounded,
              label: 'Rekomendasi menu',
              onTap: () => onSwitchTab(1),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      _HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: AppTheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rekomendasi menu', style: AppTheme.headlineMd),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih menu sesuai usia dan alergi anak.',
                        style: AppTheme.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onSwitchTab(1),
                child: const Text('Lihat rekomendasi'),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _metric(String label, String value, IconData icon, Color background) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(height: 6),
          Text(label, style: AppTheme.bodySm),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTheme.headlineMd.copyWith(
              color: AppTheme.onPrimaryFixedVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 110),
        padding: const EdgeInsets.all(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.primary, size: 25),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.labelLg.copyWith(color: AppTheme.primary),
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final Widget child;
  final Color background;

  const _HomeCard({required this.child, this.background = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: AppTheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.onSurface.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}