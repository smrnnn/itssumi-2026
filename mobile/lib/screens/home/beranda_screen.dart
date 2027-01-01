import '../../services/api_client.dart';
import '../../services/menu_api_service.dart';
import '../menu/recommendation_screen.dart';
import '../../widgets/akg_reference_card.dart';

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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!hasData || child == null) ...[
            Text('Halo, Bunda/Ayah!', style: AppTheme.headlineLgMobile),
            const SizedBox(height: 10),
            Text(
              'Tambahkan data anak untuk melihat acuan gizi dan pilihan menu.',
              style: AppTheme.bodyMd,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAddData,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah data balita'),
            ),
          ] else ...[
            _profile(child),
            const SizedBox(height: 14),
            _RecommendationButton(
              child: child,
              onCatalog: () => onSwitchTab(1),
            ),
            TextButton.icon(
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        UpdateGrowthScreen(expectedChildId: child.id),
                  ),
                );
                if (result == true && context.mounted) {
                  onDataUpdated();
                }
              },
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              label: const Text('Catat pengukuran'),
            ),
            const SizedBox(height: 4),
            AkgReferenceCard(child: child),
          ],
        ],
      ),
    );
  }

  Widget _profile(ChildProfile child) {
    final record = child.latestRecord;
    String measure(num value) => value
        .toString()
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceAll('.', ',');
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff3048ac), Color(0xff4965d5)],
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 23,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.child_care_rounded,
                  size: 28,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: AppTheme.headlineLgMobile.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
                      style: AppTheme.bodySm.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Color(0x44ffffff)),
          if (record != null) ...[
            LayoutBuilder(
              builder: (context, box) {
                final width =
                    box.maxWidth >= MediaQuery.textScalerOf(context).scale(206)
                    ? (box.maxWidth - 12) / 2
                    : box.maxWidth;
                return Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: width,
                      child: _metric(
                        'Berat badan',
                        '${measure(record.weight)} kg',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _metric(
                        'Tinggi badan',
                        '${measure(record.height)} cm',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: Colors.white,
                size: 15,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  record == null
                      ? 'Belum ada pengukuran'
                      : 'Terakhir diukur ${child.lastUpdated}',
                  style: AppTheme.bodySm.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTheme.bodySm.copyWith(color: Colors.white)),
      const SizedBox(height: 3),
      Text(value, style: AppTheme.headlineMd.copyWith(color: Colors.white)),
    ],
  );
}

class _RecommendationButton extends StatefulWidget {
  final ChildProfile child;
  final VoidCallback onCatalog;

  const _RecommendationButton({required this.child, required this.onCatalog});

  @override
  State<_RecommendationButton> createState() => _RecommendationButtonState();
}

class _RecommendationButtonState extends State<_RecommendationButton> {
  bool _busy = false;

  Future<void> _open() async {
    final id = widget.child.id;
    if (_busy || id == null) return;
    setState(() => _busy = true);
    try {
      final api = await MenuApiService.open();
      if (!mounted || widget.child.id != id) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => RecommendationScreen(
            childId: id,
            childName: widget.child.name,
            api: api,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException
                ? error.message
                : 'Rekomendasi belum bisa dibuka. Coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = widget.child.id == null;
    return FilledButton.icon(
      onPressed: _busy ? null : (catalog ? widget.onCatalog : _open),
      icon: const Icon(Icons.restaurant_menu_rounded, size: 20),
      label: Text(catalog ? 'Lihat katalog' : 'Rekomendasi menu'),
    );
  }
}
