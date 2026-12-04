import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../auth/login_screen.dart';
import '../toddler/toddler_input_screen.dart';
import '../../models/child_profile.dart';
import '../../services/child_service.dart';
import '../../services/auth_service.dart';

// Pastikan 4 import ini ada dan tidak ada typo
import 'beranda_screen.dart';
import 'menu_screen.dart';
import 'catatan_screen.dart';
import 'profil_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _hasData = false;
  ChildProfile? _childData;

  @override
  void initState() {
    super.initState();
    _loadChildData();
  }

  void _loadChildData() async {
    ChildProfile? profile;
    try {
      profile = await ChildService().getChildData();
    } catch (_) {
      profile = null;
    }
    if (mounted) {
      setState(() {
        _childData = profile;
        _hasData = profile != null;
      });
    }
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0: return "Beranda";
      case 1: return "Rekomendasi Menu";
      case 2: return "Catatan";
      case 3: return "Profil Anak";
      default: return "Beranda";
    }
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  Future<void> _navigateToInput() async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const ToddlerInputScreen()),
    );

    if (result == true) {
      _loadChildData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data Balita Berhasil Disimpan!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppTheme.primaryFixed.withOpacity(0.5), shape: BoxShape.circle),
              child: const Icon(Icons.child_care, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Text(_getAppBarTitle(), style: AppTheme.headlineMd),
          ],
        ),
        actions: [
          if (_hasData && _currentIndex == 0)
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.error),
              onPressed: () async {
                await AuthService().logout();
                if (!mounted) return;
                setState(() { _childData = null; _hasData = false; });
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                );
              },
            )
        ],
      ),

      body: _buildBody(),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: Colors.black,
          unselectedItemColor: AppTheme.primary,
          showUnselectedLabels: true,
          selectedLabelStyle: AppTheme.labelMd.copyWith(color: Colors.black, fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTheme.labelMd.copyWith(color: AppTheme.primary),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Menu'),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: 'Catatan'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
          ],
        ),
      ),
    );
  }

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