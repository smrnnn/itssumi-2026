import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/auth_service.dart';
import '../../services/api_client.dart';
import '../home/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // NOTIFIKASI
  // ==========================================

  void _notify(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppTheme.error : null,
      ),
    );
  }

  // ==========================================
  // PROSES LOGIN FASTAPI + JWT
  // ==========================================

  Future<void> _handleLogin() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      final success = await AuthService().login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (!success) {
        _notify('Email atau kata sandi salah!', error: true);
        return;
      }

      _notify('Login berhasil!');

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => DashboardScreen()),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      _notify(error.message, error: true);
    } catch (_) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      _notify('Gagal masuk. Silakan coba kembali.', error: true);
    }
  }

  // ==========================================
  // TAMPILAN HALAMAN LOGIN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 18,

        title: Row(
          children: [
            const AppLogo(size: 44, iconOnly: true),

            const SizedBox(width: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ItsSumi', style: AppTheme.bodySm),

                Text('Masuk', style: AppTheme.headlineMd),
              ],
            ),
          ],
        ),

        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.outlineVariant),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    const SizedBox(height: 10),

                    const Center(child: AppLogo(size: 140)),

                    const SizedBox(height: 12),

                    Text(
                      'Rekomendasi Menu Gizi Balita',
                      textAlign: TextAlign.center,
                      style: AppTheme.headlineLgMobile.copyWith(height: 1.22),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Tumbuh kembang optimal dengan nutrisi penuh cinta setiap hari.',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyMd.copyWith(
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 22),

                    Card(
                      margin: EdgeInsets.zero,

                      child: Padding(
                        padding: const EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,

                          children: [
                            // EMAIL

                            CustomTextField(
                              label: 'Email orang tua',
                              hintText: 'Email orang tua',
                              prefixIcon: Icons.mail_outline,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              enabled: !_isLoading,

                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Email tidak boleh kosong';
                                }

                                if (!value.contains('@')) {
                                  return 'Format email tidak valid';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // PASSWORD
                            CustomTextField(
                              label: 'Kata sandi',
                              hintText: 'Kata sandi',
                              prefixIcon: Icons.lock_outline,
                              controller: _passwordController,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              enabled: !_isLoading,

                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Kata sandi tidak boleh kosong';
                                }

                                return null;
                              },
                            ),

                            // LUPA PASSWORD
                            Align(
                              alignment: Alignment.centerRight,

                              child: TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () => _notify(
                                        'Fitur lupa kata sandi belum tersedia.',
                                      ),

                                child: const Text('Lupa password?'),
                              ),
                            ),

                            // TOMBOL LOGIN
                            ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,

                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Masuk →'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'atau masuk dengan',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodySm,
                    ),

                    const SizedBox(height: 10),

                    // GOOGLE DAN APPLE
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _notify('Login Google belum tersedia.'),

                            child: const Text('Google'),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _notify('Login Apple belum tersedia.'),

                            child: const Text('Apple'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // NAVIGASI KE REGISTRASI
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,

                      children: [
                        Text('Belum punya akun?', style: AppTheme.bodyMd),

                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen(),
                                  ),
                                ),

                          child: const Text('Daftar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
