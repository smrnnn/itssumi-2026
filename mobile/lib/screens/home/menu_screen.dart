import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../models/menu_item.dart';
import '../../services/api_client.dart';
import '../../services/menu_api_service.dart';
import '../../widgets/menu_photo.dart';
import '../menu/menu_detail_screen.dart';
import '../menu/recommendation_screen.dart';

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
  bool _loading = true;
  bool _hasMore = false;
  bool _sessionExpired = false;
  int _generation = 0;
  int _offset = 0;
  String? _error;
  MenuApiService? _api;
  final List<MenuItem> _menus = [];

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() => _load(append: false);

  Future<void> _load({required bool append}) async {
    if (append && (_loading || !_hasMore)) return;
    final generation = ++_generation;
    final type = _main ? 'utama' : 'selingan';
    final offset = append ? _offset : 0;

    setState(() {
      _loading = true;
      _error = null;
      _sessionExpired = false;
      if (!append) {
        _menus.clear();
        _offset = 0;
        _hasMore = false;
      }
    });

    try {
      final api = _api ?? await MenuApiService.open();
      if (!mounted || generation != _generation) return;
      _api = api;
      final page = await api.listMenus(type: type, offset: offset);
      if (!mounted || generation != _generation) return;

      setState(() {
        final existing = _menus.map((menu) => menu.id).toSet();
        _menus.addAll(page.where((menu) => existing.add(menu.id)));
        _offset = offset + page.length;
        _hasMore = page.length == MenuApiService.pageSize;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _sessionExpired = error.statusCode == 401;
        if (_sessionExpired) {
          _menus.clear();
          _hasMore = false;
        }
        _error = _sessionExpired
            ? 'Sesi berakhir. Keluar lalu masuk kembali.'
            : error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = 'Gagal memuat menu. Coba lagi.';
        _loading = false;
      });
    }
  }

  void _selectCategory(bool main) {
    if (_main == main) return;
    setState(() => _main = main);
    _loadFirst();
  }

  Future<void> _openDetail(MenuItem menu) async {
    final api = _api;
    if (api == null) return;
    // Detail mengambil data lagi dari backend, bukan dari resep demo.
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => MenuDetailScreen(menuId: menu.id, api: api),
      ),
    );
    if (mounted) await _loadFirst();
  }

  Future<void> _openRecommendations(ChildProfile child) async {
    final api = _api;
    final childId = child.id;
    if (api == null || childId == null || _sessionExpired) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendationScreen(
          childId: childId,
          childName: child.name,
          api: api,
        ),
      ),
    );
    if (mounted) await _loadFirst();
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

  Widget _notice(String text) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppTheme.tertiaryFixed,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 19, color: AppTheme.tertiary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTheme.bodySm.copyWith(color: AppTheme.onTertiaryFixed),
          ),
        ),
      ],
    ),
  );

  Widget _state(String title, String message, {VoidCallback? action}) => _card(
    Column(
      children: [
        const CircleAvatar(
          radius: 32,
          backgroundColor: AppTheme.surfaceContainer,
          child: Icon(
            Icons.restaurant_menu_rounded,
            size: 30,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(title, style: AppTheme.headlineMd, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(message, style: AppTheme.bodyMd, textAlign: TextAlign.center),
        if (action != null) ...[
          const SizedBox(height: 12),
          FilledButton(onPressed: action, child: const Text('Coba lagi')),
        ],
      ],
    ),
  );

  Widget _category(String label, bool main) {
    final selected = _main == main;
    return OutlinedButton(
      onPressed: () => _selectCategory(main),
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppTheme.primary : Colors.white,
        foregroundColor: selected ? Colors.white : AppTheme.primary,
        side: BorderSide(
          color: selected ? AppTheme.primary : AppTheme.outlineVariant,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  Widget _tag(String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AppTheme.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      value,
      style: AppTheme.labelMd.copyWith(color: AppTheme.primary),
    ),
  );

  Widget _menuCard(MenuItem menu) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MenuPhoto(menuId: menu.id, photoPath: menu.photoPath, api: _api),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _tag(menu.ageLabel),
            if (menu.mealTime != null) _tag(menu.mealTime!),
          ],
        ),
        const SizedBox(height: 8),
        Text(menu.name, style: AppTheme.headlineMd),
        if (menu.minutes != null || menu.texture != null) ...[
          const SizedBox(height: 5),
          Text(
            [
              if (menu.minutes != null) '${menu.minutes} menit',
              if (menu.texture != null) menu.texture!,
            ].join(' · '),
            style: AppTheme.bodySm,
          ),
        ],
        if (menu.description != null) ...[
          const SizedBox(height: 8),
          Text(
            menu.description!,
            style: AppTheme.bodyMd,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _openDetail(menu),
            child: const Text('Lihat resep & bahan'),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    final error = _error;
    return RefreshIndicator(
      onRefresh: _loadFirst,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        children: [
          Text('Katalog menu', style: AppTheme.headlineLgMobile),
          const SizedBox(height: 6),
          Text(
            'Jelajahi menu yang telah dipublikasikan.',
            style: AppTheme.bodyMd,
          ),
          const SizedBox(height: 16),
          if (widget.hasData && child != null) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primaryFixed,
                        child: Icon(
                          Icons.child_care,
                          size: 30,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(child.name, style: AppTheme.headlineMd),
                            const SizedBox(height: 5),
                            Text(
                              'Cek kandidat menu sesuai profil dan konfirmasi alergi.',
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
                    child: FilledButton.icon(
                      onPressed:
                          _loading ||
                              _sessionExpired ||
                              _api == null ||
                              child.id == null
                          ? null
                          : () => _openRecommendations(child),
                      icon: const Icon(Icons.restaurant_menu_rounded),
                      label: const Text('Cek rekomendasi untuk anak'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ] else ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Belum ada profil balita', style: AppTheme.headlineMd),
                  const SizedBox(height: 8),
                  Text(
                    'Katalog tetap dapat dilihat. Lengkapi profil untuk mendapatkan rekomendasi personal.',
                    style: AppTheme.bodySm,
                  ),
                  TextButton(
                    onPressed: widget.onAddData,
                    child: const Text('Tambah data balita'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          _notice(
            'Katalog umum, bukan rekomendasi untuk usia atau alergi anak. Periksa detail bahan sebelum menggunakan resep.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _category('Menu utama', true)),
              const SizedBox(width: 8),
              Expanded(child: _category('Menu selingan', false)),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading && _menus.isEmpty)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            )
          else if (error != null && _menus.isEmpty)
            _state(
              _sessionExpired ? 'Sesi tidak berlaku' : 'Gagal memuat katalog',
              error,
              action: _sessionExpired ? null : _loadFirst,
            )
          else if (_menus.isEmpty)
            _state(
              'Belum ada menu',
              'Belum ada menu terpublikasi dalam kategori ini.',
            )
          else ...[
            for (final menu in _menus) ...[
              _menuCard(menu),
              const SizedBox(height: 14),
            ],
            if (error != null) ...[_notice(error), const SizedBox(height: 10)],
            if (_hasMore)
              OutlinedButton(
                onPressed: _loading ? null : () => _load(append: true),
                child: Text(_loading ? 'Memuat...' : 'Muat menu lainnya'),
              ),
          ],
        ],
      ),
    );
  }
}
