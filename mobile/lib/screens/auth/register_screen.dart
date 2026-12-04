import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>(); // Kunci validasi form

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isTermsAccepted = false; // Default tidak dicentang
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      if (!_isTermsAccepted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda harus menyetujui Syarat & Ketentuan'), backgroundColor: Colors.red),
        );
        return;
      }

      setState(() => _isLoading = true);

      // Simpan akun baru ke local storage
      await AuthService().register(
        _emailController.text.trim(),
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi Berhasil! Silakan Login.')),
      );

      Navigator.pop(context); // Kembali ke halaman Login
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form( // BUNGKUS DENGAN FORM
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppTheme.onSurface),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(backgroundColor: AppTheme.surfaceContainerLow),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3)),
                      ),
                      child: Text("LANGKAH 1 DARI 2", style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Welcome Texts
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryFixed.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.child_care, size: 18, color: AppTheme.onPrimaryFixedVariant),
                      const SizedBox(width: 8),
                      Text("Aplikasi Sahabat Nutrisi Anak", style: AppTheme.labelMd.copyWith(color: AppTheme.onPrimaryFixedVariant)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text("Mulai Pantau Tumbuh Kembang Si Kecil", style: AppTheme.headlineMd.copyWith(fontSize: 28, height: 1.2)),
                const SizedBox(height: 8),
                Text(
                  "Buat akun untuk mendampingi nutrisi dan gizi optimal anak Anda setiap hari secara presisi dan terukur.",
                  style: AppTheme.bodyMd.copyWith(color: AppTheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),

                // Form Fields
                CustomTextField(
                  label: "Nama Lengkap Orang Tua / Pengasuh",
                  hintText: "Bunda Siti Nurhaliza",
                  prefixIcon: Icons.person_outline,
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Nama tidak boleh kosong';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: "Alamat Email",
                  hintText: "bunda.siti@example.com",
                  prefixIcon: Icons.mail_outline,
                  controller: _emailController,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Email tidak boleh kosong';
                    if (!value.contains('@')) return 'Format email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: "Kata Sandi",
                  hintText: "••••••••••••",
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  controller: _passwordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Kata sandi tidak boleh kosong';
                    if (value.length < 8) return 'Minimal 8 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 14, color: AppTheme.outline),
                    const SizedBox(width: 6),
                    Text("Minimal 8 karakter dengan kombinasi huruf dan angka", style: AppTheme.bodySm),
                  ],
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: "Konfirmasi Kata Sandi",
                  hintText: "••••••••••••",
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  controller: _confirmPasswordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Konfirmasi kata sandi tidak boleh kosong';
                    // Cek apakah isinya sama dengan kolom password di atas
                    if (value != _passwordController.text) return 'Kata sandi tidak cocok';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Checkbox T&C
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _isTermsAccepted,
                      onChanged: (val) => setState(() => _isTermsAccepted = val!),
                      activeColor: AppTheme.primary,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: RichText(
                          text: TextSpan(
                            style: AppTheme.bodyMd.copyWith(fontSize: 13, color: AppTheme.onSurfaceVariant),
                            children: [
                              const TextSpan(text: "Saya menyetujui "),
                              TextSpan(text: "Syarat & Ketentuan", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                              const TextSpan(text: " serta "),
                              TextSpan(text: "Kebijakan Privasi", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                              const TextSpan(text: " aplikasi Gizi Balita."),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.onPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Daftar Akun", style: AppTheme.labelLg.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.onPrimary)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}