import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../services/child_service.dart';

class ToddlerInputScreen extends StatefulWidget {
  const ToddlerInputScreen({Key? key}) : super(key: key);

  @override
  State<ToddlerInputScreen> createState() => _ToddlerInputScreenState();
}

class _ToddlerInputScreenState extends State<ToddlerInputScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _selectedGender = 'Laki-laki';
  bool _isLoading = false;
  final List<String> _selectedAllergies = [];

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Format tanggal hari ini untuk log
      final now = DateTime.now();
      String today = "${now.day}/${now.month}/${now.year}";

      ChildProfile newProfile = ChildProfile(
        name: _nameController.text.trim(),
        birthDate: _birthDateController.text,
        gender: _selectedGender,
        weight: _weightController.text,
        height: _heightController.text,
        allergies: _selectedAllergies,
        lastUpdated: today, // Set tanggal hari ini
        history: [
          // Buat riwayat pertama
          GrowthRecord(
              date: today,
              weight: double.parse(_weightController.text),
              height: double.parse(_heightController.text)
          )
        ],
      );

      await ChildService().saveChildData(newProfile);
      setState(() => _isLoading = false);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tambah Data Balita", style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
            Text("Langkah 1 dari 2: Profil & Pertumbuhan", style: AppTheme.bodySm),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: 0.5,
            backgroundColor: AppTheme.surfaceContainerHigh,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            minHeight: 4,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            _buildSectionCard(
              title: "Identitas Si Kecil",
              icon: Icons.child_care,
              children: [
                _buildLabel("Nama Lengkap Balita *"),
                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration("Contoh: Andi Pratama", Icons.badge),
                  validator: (val) => val!.isEmpty ? 'Nama tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),

                _buildLabel("Tanggal Lahir *"),
                TextFormField(
                  controller: _birthDateController,
                  readOnly: true,
                  decoration: _inputDecoration("Pilih Tanggal", Icons.calendar_month).copyWith(
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryFixed.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.cake, size: 18, color: AppTheme.primary),
                    ),
                  ),
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      _birthDateController.text = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    }
                  },
                  validator: (val) => val!.isEmpty ? 'Tanggal lahir tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),

                _buildLabel("Jenis Kelamin *"),
                Row(
                  children: [
                    Expanded(child: _buildGenderOption("Laki-laki", Icons.boy)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildGenderOption("Perempuan", Icons.girl)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionCard(
              title: "Pengukuran Terkini",
              icon: Icons.straighten,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Berat (BB)"),
                          TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration("0.0", null).copyWith(
                              suffixText: "KG",
                              suffixStyle: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary),
                            ),
                            validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Tinggi (TB)"),
                          TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration("0.0", null).copyWith(
                              suffixText: "CM",
                              suffixStyle: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary),
                            ),
                            validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionCard(
              title: "Riwayat Alergi Makanan",
              icon: Icons.health_and_safety,
              iconColor: AppTheme.errorContainer,
              children: [
                Text("Pilih jenis alergi si kecil untuk memfilter resep secara otomatis.", style: AppTheme.bodySm),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildAllergyChip("Telur", Icons.egg),
                    _buildAllergyChip("Kacang Tanah", Icons.grain),
                    _buildAllergyChip("Susu Sapi", Icons.water_drop),
                    _buildAllergyChip("Ikan/Seafood", Icons.set_meal),
                    _buildAllergyChip("Gandum", Icons.bakery_dining),
                    _buildAllergyChip("Tidak Ada", Icons.task_alt),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Batal", style: AppTheme.labelLg.copyWith(color: AppTheme.onSurfaceVariant)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Simpan & Lanjutkan", style: AppTheme.labelLg.copyWith(color: AppTheme.onPrimary, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData? icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTheme.bodyMd.copyWith(color: AppTheme.outline.withOpacity(0.6)),
      suffixIcon: icon != null ? Icon(icon, color: AppTheme.outline) : null,
      filled: true,
      fillColor: AppTheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, Color? iconColor, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor ?? AppTheme.primary, size: 24),
              const SizedBox(width: 8),
              Text(title, style: AppTheme.headlineMd.copyWith(fontSize: 16)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(height: 1, color: Color(0xFFEEEEEE)),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildGenderOption(String label, IconData icon) {
    bool isSelected = _selectedGender == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryFixed.withOpacity(0.2) : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppTheme.primary : AppTheme.outline, size: 24),
            const SizedBox(width: 8),
            Text(label, style: AppTheme.labelLg.copyWith(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildAllergyChip(String label, IconData icon) {
    bool isSelected = _selectedAllergies.contains(label);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (label == "Tidak Ada") {
            _selectedAllergies.clear();
            _selectedAllergies.add(label);
          } else {
            _selectedAllergies.remove("Tidak Ada");
            if (isSelected) {
              _selectedAllergies.remove(label);
            } else {
              _selectedAllergies.add(label);
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryFixed.withOpacity(0.2) : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(label, style: AppTheme.labelMd.copyWith(color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            if (isSelected) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check_circle, size: 14, color: AppTheme.primary),
            ]
          ],
        ),
      ),
    );
  }
}