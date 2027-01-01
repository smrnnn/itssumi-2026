import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../auth/login_screen.dart';
import '../toddler/toddler_input_screen.dart';
import '../../models/child_profile.dart';
import '../../services/child_service.dart';
import '../../services/auth_service.dart';
import '../../services/api_client.dart';

import 'beranda_screen.dart';
import 'catatan_screen.dart';
import 'profil_screen.dart';
import 'menu_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  bool _hasData = false;
  bool _isLoggingOut = false;
  bool _loadingChildData = true;
  bool _loadFailed = false;
  bool _sessionExpired = false;
  bool _openingInput = false;
  int _loadGeneration = 0;

  ChildProfile? _childData;

  @override
  void initState() {
    super.initState();
    _loadChildData();
  }

  // ==========================================
  // MEMUAT DATA BALITA
  // ==========================================

  Future<void> _loadChildData() async {
    if (!mounted) return;

    final generation = ++_loadGeneration;
    setState(() {
      _loadingChildData = true;
      _loadFailed = false;
      _sessionExpired = false;
      _childData = null;
      _hasData = false;
    });

    try {
      final profile = await ChildService().getRemoteChildData();

      if (!mounted || generation != _loadGeneration) return;

      setState(() {
        _childData = profile;
        _hasData = profile != null;
        _loadingChildData = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadingChildData = false;
        _loadFailed = true;
        _sessionExpired = error.statusCode == 401;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;

      setState(() {
        _loadingChildData = false;
        _loadFailed = true;
      });
    }
  }

  // ==========================================
  // JUDUL HALAMAN
  // ==========================================

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Beranda';
      case 1:
        return 'Katalog Menu';
      case 2:
        return 'Catatan';
      case 3:
        return 'Profil Anak';
      default:
        return 'Beranda';
    }
  }

  // ==========================================
  // PERPINDAHAN TAB
  // ==========================================

  void _switchTab(int index) {
    if (_isLoggingOut) return;

    setState(() {
      _currentIndex = index;
    });
    // ItsSumi 25.2 - muat ulang saat Catatan dibuka atau dipilih kembali.
    if (index == 2) {
      _loadChildData();
    }
  }

  // ==========================================
  // TAMBAH DATA BALITA
  // ==========================================

  Future<void> _navigateToInput() async {
    if (_openingInput || _isLoggingOut) return;

    setState(() => _openingInput = true);

    try {
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const ToddlerInputScreen()),
      );

      // Periksa ulang walaupun pengguna kembali tanpa status sukses:
      // profil mungkin sudah tersimpan sementara pengukuran belum.
      if (mounted) {
        await _loadChildData();
      }
    } finally {
      if (mounted) setState(() => _openingInput = false);
    }
  }

  // ==========================================
  // FUNGSI TOMBOL BACK
  // ==========================================

  Future<void> _handleBack() async {
    if (_isLoggingOut) return;

    if (_currentIndex != 0) {
      _switchTab(0);
    } else {
      await _handleLogout();
    }
  }

  // ==========================================
  // FUNGSI LOGOUT
  // ==========================================

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text('Keluar dari akun?', style: AppTheme.headlineMd),
            content: Text(
              'Anda akan kembali ke halaman login. '
              'Data balita yang tersimpan tidak akan dihapus.',
              style: AppTheme.bodyMd,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Keluar'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;

      await AuthService().logout();

      if (!mounted) return;

      _loadGeneration++;
      setState(() {
        _childData = null;
        _hasData = false;
      });

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal keluar. Silakan coba kembali.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  // ==========================================
  // TAMPILAN DASHBOARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.surface,

        // HEADER
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 72,
          automaticallyImplyLeading: false,

          // TOMBOL BACK SELALU TAMPIL
          leadingWidth: 56,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: IconButton(
              tooltip: 'Kembali',
              onPressed: _isLoggingOut ? null : _handleBack,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
            ),
          ),

          titleSpacing: 0,

          title: Row(
            children: [
              const AppLogo(size: 40, iconOnly: true),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('ItsSumi', style: AppTheme.bodySm),
                    Text(
                      _getAppBarTitle(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.headlineMd.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // TOMBOL LOGOUT SELALU TAMPIL
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                tooltip: 'Keluar dari akun',
                onPressed: _isLoggingOut ? null : _handleLogout,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.errorContainer,
                  minimumSize: const Size(44, 44),
                ),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.error,
                  size: 22,
                ),
              ),
            ),
          ],

          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 1,
              color: AppTheme.outlineVariant,
            ),
          ),
        ),

        // ISI HALAMAN
        body: _buildBody(),

        // BOTTOM NAVIGATION
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.outlineVariant)),
          ),
          child: NavigationBar(
            height: 72,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppTheme.primaryFixed,
            selectedIndex: _currentIndex,
            onDestinationSelected: _switchTab,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_menu_outlined),
                selectedIcon: Icon(
                  Icons.restaurant_menu,
                  color: AppTheme.primary,
                ),
                label: 'Menu',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book, color: AppTheme.primary),
                label: 'Catatan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: AppTheme.primary,
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MENAMPILKAN HALAMAN BERDASARKAN TAB
  // ==========================================

  Widget _stateCard(
    String title,
    String description, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTheme.headlineMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: AppTheme.bodyMd,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loadingChildData) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (_sessionExpired) {
      return _stateCard(
        'Sesi berakhir atau berubah',
        'Masuk kembali untuk memuat data balita yang tersimpan.',
        actionLabel: 'Masuk kembali',
        onAction: _isLoggingOut ? null : _handleLogout,
      );
    }

    if (_loadFailed) {
      return _stateCard(
        'Gagal memuat data balita',
        'Periksa koneksi backend. Jika sesi berakhir, masuk kembali.',
        actionLabel: 'Coba lagi',
        onAction: _loadChildData,
      );
    }

    final child = _childData;

    // Profil tanpa pengukuran dapat terjadi setelah kegagalan
    // salah satu tahap penyimpanan awal. Jangan dianggap belum punya anak.
    if (child != null && !child.hasMeasurement) {
      return _stateCard(
        'Lengkapi data ${child.name}',
        'Profil anak sudah tersimpan. Lanjutkan pengisian alergi '
            'dan pengukuran awal.',
        actionLabel: 'Lengkapi data balita',
        onAction: _navigateToInput,
      );
    }

    switch (_currentIndex) {
      case 0:
        return BerandaScreen(
          hasData: _hasData,
          childData: _childData,
          onSwitchTab: _switchTab,
          onAddData: _navigateToInput,
          onDataUpdated: _loadChildData,
        );

      case 1:
        return MenuScreen(
          hasData: _hasData,
          childData: _childData,
          onAddData: _navigateToInput,
        );

      case 2:
        return CatatanScreen(
          hasData: _hasData,
          childData: _childData,
          onAddData: _navigateToInput,
          onDataUpdated: _loadChildData,
        );

      case 3:
        return ProfilScreen(
          hasData: _hasData,
          childData: _childData,
          onSwitchTab: _switchTab,
          onAddData: _navigateToInput,
          onDataUpdated: _loadChildData,
        );

      default:
        return const SizedBox();
    }
  }
}
