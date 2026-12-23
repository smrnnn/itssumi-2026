import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ItsSumi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SessionGate(),
    );
  }
}

// ==========================================
// PEMERIKSAAN SESI JWT
// ==========================================

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late Future<bool> _session;

  @override
  void initState() {
    super.initState();

    _session = AuthService().isLoggedIn();
  }

  void _retry() {
    setState(() {
      _session = AuthService().isLoggedIn();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _session,

      builder: (context, snapshot) {
        // PEMERIKSAAN SEDANG BERJALAN

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          );
        }

        // KONEKSI BACKEND BERMASALAH

        if (snapshot.hasError) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 56),

                      const SizedBox(height: 16),

                      const Text(
                        'Tidak dapat memeriksa sesi. '
                        'Pastikan server dan koneksi tersedia.',
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 16),

                      ElevatedButton(
                        onPressed: _retry,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // TOKEN JWT MASIH VALID

        if (snapshot.data == true) {
          return DashboardScreen();
        }

        // BELUM LOGIN ATAU TOKEN TIDAK VALID

        return const LoginScreen();
      },
    );
  }
}
