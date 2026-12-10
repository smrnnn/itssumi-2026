import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../auth/login_screen.dart';
import '../toddler/toddler_input_screen.dart';
import '../../models/child_profile.dart';
import '../../services/child_service.dart';
import '../../services/auth_service.dart';

import 'beranda_screen.dart';
import 'menu_screen.dart';
import 'catatan_screen.dart';
import 'profil_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  bool _hasData = false;
  bool _isLoggingOut = false;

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
    ChildProfile? profile;

    try {
      profile = await ChildService().getChildData();
    } catch (_) {
      profile = null;
    }

    if (!mounted) return;

    setState(() {
      _childData = profile;
      _hasData = profile != null;
    });
  }

  // ==========================================
  // JUDUL HALAMAN
  // ==========================================

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Beranda';
      case 1:
        return 'Rekomendasi Menu';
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
  }

  // ==========================================
  // TAMBAH DATA BALITA
  // ==========================================

  Future<void> _navigateToInput() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ToddlerInputScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadChildData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data balita berhasil disimpan!'),
        ),
      );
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
            title: Text(
              'Keluar dari akun?',
              style: AppTheme.headlineMd,
            ),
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

      setState(() {
        _childData = null;
        _hasData = false;
      });

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal keluar. Silakan coba kembali.',
          ),
        ),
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
              onPressed: _isLoggingOut
                  ? null
                  : _handleBack,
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
              const AppLogo(
                size: 40,
                iconOnly: true,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ItsSumi',
                      style: AppTheme.bodySm,
                    ),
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
                onPressed: _isLoggingOut
                    ? null
                    : _handleLogout,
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
            border: Border(
              top: BorderSide(
                color: AppTheme.outlineVariant,
              ),
            ),
          ),
          child: NavigationBar(
            height: 72,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppTheme.primaryFixed,
            selectedIndex: _currentIndex,
            onDestinationSelected: _switchTab,
            labelBehavior:
            NavigationDestinationLabelBehavior
                .alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppTheme.primary,
                ),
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
                selectedIcon: Icon(
                  Icons.menu_book,
                  color: AppTheme.primary,
                ),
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

  Widget _buildBody() {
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
