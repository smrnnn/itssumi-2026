import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/auth_service.dart';
import '../../services/api_client.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isTermsAccepted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
  // PROSES REGISTRASI FASTAPI
  // ==========================================

  Future<void> _handleRegister() async {
    if (_isLoading || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_isTermsAccepted) {
      _notify('Anda harus menyetujui Syarat & Ketentuan.', error: true);
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      final success = await AuthService().register(
        _emailController.text.trim(),
        _passwordController.text,
        name: _nameController.text.trim(),
        passwordConfirmation: _confirmPasswordController.text,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (!success) {
        _notify(
          'Email sudah terdaftar. Gunakan email lain atau masuk.',
          error: true,
        );
        return;
      }

      _notify('Registrasi berhasil! Silakan login.');

      // Kembali ke halaman login setelah registrasi berhasil.
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      _notify(error.message, error: true);
    } catch (_) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      _notify('Registrasi gagal. Silakan coba kembali.', error: true);
    }
  }

  // ==========================================
  // TAMPILAN HALAMAN REGISTRASI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,

      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        ),

        titleSpacing: 0,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ItsSumi', style: AppTheme.bodySm),
            Text('Daftar akun', style: AppTheme.headlineMd),
          ],
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: AppLogo(size: 44, iconOnly: true),
          ),
        ],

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
                    Text(
                      'Mulai pantau tumbuh kembang si kecil',
                      style: AppTheme.headlineLgMobile.copyWith(height: 1.22),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Buat akun untuk mendampingi nutrisi dan gizi optimal anak setiap hari.',
                      style: AppTheme.bodyMd.copyWith(
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Card(
                      margin: EdgeInsets.zero,

                      child: Padding(
                        padding: const EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,

                          children: [
                            // NAMA LENGKAP

                            CustomTextField(
                              label: 'Nama lengkap orang tua / pengasuh',
                              hintText: 'Nama lengkap orang tua / pengasuh',
                              prefixIcon: Icons.person_outline,
                              controller: _nameController,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              enabled: !_isLoading,

                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nama tidak boleh kosong';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // ALAMAT EMAIL
                            CustomTextField(
                              label: 'Alamat email',
                              hintText: 'Alamat email',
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

                            // KATA SANDI
                            CustomTextField(
                              label: 'Kata sandi',
                              hintText: 'Kata sandi',
                              prefixIcon: Icons.lock_outline,
                              controller: _passwordController,
                              isPassword: true,
                              textInputAction: TextInputAction.next,
                              enabled: !_isLoading,

                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Kata sandi tidak boleh kosong';
                                }

                                if (value.length < 8) {
                                  return 'Minimal 8 karakter';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'Minimal 8 karakter; disarankan kombinasi huruf dan angka.',
                              style: AppTheme.bodySm,
                            ),

                            const SizedBox(height: 16),

                            // KONFIRMASI KATA SANDI
                            CustomTextField(
                              label: 'Konfirmasi kata sandi',
                              hintText: 'Konfirmasi kata sandi',
                              prefixIcon: Icons.lock_outline,
                              controller: _confirmPasswordController,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              enabled: !_isLoading,

                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Konfirmasi kata sandi tidak boleh kosong';
                                }

                                if (value != _passwordController.text) {
                                  return 'Kata sandi tidak cocok';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 10),

                            // SYARAT DAN KETENTUAN
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,

                              controlAffinity: ListTileControlAffinity.leading,

                              value: _isTermsAccepted,

                              onChanged: _isLoading
                                  ? null
                                  : (value) => setState(
                                      () => _isTermsAccepted = value ?? false,
                                    ),

                              title: Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Saya menyetujui '),

                                    TextSpan(
                                      text: 'Syarat & Ketentuan',
                                      style: AppTheme.labelLg.copyWith(
                                        color: AppTheme.primary,
                                      ),
                                    ),

                                    const TextSpan(text: ' serta '),

                                    TextSpan(
                                      text: 'Kebijakan Privasi.',
                                      style: AppTheme.labelLg.copyWith(
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ],
                                ),

                                style: AppTheme.bodySm,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // TOMBOL REGISTRASI
                            ElevatedButton(
                              onPressed: _isLoading ? null : _handleRegister,

                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Daftar akun →'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'atau daftar dengan',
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
                                : () =>
                                      _notify('Daftar Google belum tersedia.'),

                            child: const Text('Google'),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _notify('Daftar Apple belum tersedia.'),

                            child: const Text('Apple'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // KEMBALI KE HALAMAN LOGIN
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,

                      children: [
                        Text('Sudah punya akun?', style: AppTheme.bodyMd),

                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : () => Navigator.of(context).pop(),

                          child: const Text('Masuk sekarang'),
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
