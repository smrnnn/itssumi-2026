import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../models/menu_item.dart';

import '../../services/api_client.dart';
import '../../services/menu_api_service.dart';
import '../../utils/calculation_helper.dart';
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

  bool get _canShowCatalog => widget.hasData && widget.childData?.id != null;

  @override
  void initState() {
    super.initState();
    if (_canShowCatalog) {
      _loadFirst();
    } else {
      _loading = false;
    }
  }

  @override
  void didUpdateWidget(covariant MenuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hadProfile = oldWidget.hasData && oldWidget.childData?.id != null;
    final childChanged = oldWidget.childData?.id != widget.childData?.id;
    if (hadProfile != _canShowCatalog || childChanged) {
      // Batalkan hasil request lama setelah profil anak berubah.
      _generation++;
      _api = null;
      _menus.clear();
      _offset = 0;
      _hasMore = false;
      _sessionExpired = false;
      _error = null;
      _loading = false;
      _main = true;
      if (_canShowCatalog) _loadFirst();
    }
  }

  Future<void> _loadFirst() => _load(append: false);

  Future<void> _load({required bool append}) async {
    if (!_canShowCatalog) return;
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
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: () => _selectCategory(main),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? AppTheme.primaryFixed : Colors.white,
          foregroundColor: selected ? AppTheme.primary : AppTheme.onSurface,
          side: const BorderSide(color: AppTheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(main ? Icons.ramen_dining : Icons.bakery_dining, size: 18),
            const SizedBox(width: 5),
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }

  Widget _profileBanner(ChildProfile child) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff3048ac), Color(0xff4965d5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.child_care, color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: AppTheme.headlineMd.copyWith(color: Colors.white),
                  ),
                  Text(
                    CalculationHelper.calculateAge(child.birthDate),
                    style: AppTheme.bodySm.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primary,
              disabledBackgroundColor: Colors.white70,
              disabledForegroundColor: AppTheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed:
                _loading || _sessionExpired || _api == null || child.id == null
                ? null
                : () => _openRecommendations(child),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_menu_rounded, size: 18),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Lihat rekomendasi anak',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _menuCard(MenuItem menu) {
    final name = menu.name
        .replaceFirst(
          RegExp(
            r'\s*(?:\[USDA\]\s*)?\(\d+\s*[-â€“]\s*\d+\s*bulan\)\s*$',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _openDetail(menu),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 96,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: 184,
                    height: 192,
                    child: MenuPhoto(
                      menuId: menu.id,
                      photoPath: menu.photoPath,
                      api: _api,
                      height: 192,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? menu.name : name,
                      style: AppTheme.labelLg.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      [
                        menu.ageLabel,
                        if (menu.mealTime != null) menu.mealTime!,
                      ].join(' \u00B7 '),
                      style: AppTheme.bodySm,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (menu.energy != null) ...[
                          const Icon(
                            Icons.bolt_rounded,
                            color: Color(0xffce7800),
                            size: 17,
                          ),
                          const SizedBox(width: 2),
                        ],
                        Expanded(
                          child: Text(
                            menu.energy == null
                                ? 'Lihat resep'
                                : '${formatMenuNumber(menu.energy)} kkal',
                            style: AppTheme.labelMd,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppTheme.primary,
                          semanticLabel: 'Buka resep',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    if (child == null || !_canShowCatalog) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
        children: [
          _card(
            Column(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.primaryFixed,
                  child: Icon(
                    Icons.child_care_rounded,
                    size: 30,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Lengkapi data anak',
                  style: AppTheme.headlineMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tambahkan profil anak untuk melihat katalog dan rekomendasi menu.',
                  style: AppTheme.bodySm,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onAddData,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah data anak'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final error = _error;
    return RefreshIndicator(
      onRefresh: _loadFirst,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          // Profil anak telah diperiksa sebelum katalog dibangun.
          _profileBanner(child),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _category('Menu utama', true)),
              const SizedBox(width: 8),
              Expanded(child: _category('Selingan', false)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppTheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Katalog belum disaring sesuai usia dan alergi anak.',
                  style: AppTheme.bodySm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
