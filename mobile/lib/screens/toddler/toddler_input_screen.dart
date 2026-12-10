import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../services/child_service.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_form_widgets.dart';

class ToddlerInputScreen extends StatefulWidget {
  const ToddlerInputScreen({super.key});

  @override
  State<ToddlerInputScreen> createState() => _ToddlerInputScreenState();
}

class _ToddlerInputScreenState extends State<ToddlerInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _otherController = TextEditingController();
  final _allergyOptions = <String>[
    'Telur', 'Kacang Tanah', 'Susu Sapi', 'Ikan/Seafood', 'Gandum', 'Kedelai',
  ];
  final _selectedAllergies = <String>{};
  String _selectedGender = 'Laki-laki';
  bool _noAllergies = false;
  bool _saving = false;
  DateTime? _birthDate;

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? today,
      firstDate: DateTime(2015),
      lastDate: today,
      helpText: 'Pilih tanggal lahir',
    );
    if (!mounted || selected == null) return;
    setState(() {
      _birthDate = selected;
      _birthDateController.text = formatGrowthDate(selected);
    });
  }

  void _toggleAllergy(String label, bool selected) {
    setState(() {
      _noAllergies = false;
      if (selected) {
        _selectedAllergies.add(label);
      } else {
        _selectedAllergies.remove(label);
      }
    });
  }

  void _addOtherAllergy() {
    final input = _otherController.text.trim();
    if (input.isEmpty) return;
    if (input.toLowerCase() == 'tidak ada' ||
        input.toLowerCase() == 'tidak ada alergi') {
      setState(() {
        _noAllergies = true;
        _selectedAllergies.clear();
        _otherController.clear();
      });
      return;
    }
    setState(() {
      final matches = _allergyOptions.where(
            (item) => item.toLowerCase() == input.toLowerCase(),
      );
      final label = matches.isEmpty ? input : matches.first;
      if (matches.isEmpty) _allergyOptions.add(label);
      _noAllergies = false;
      _selectedAllergies.add(label);
      _otherController.clear();
    });
  }

  Future<void> _handleSave() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    if (_otherController.text.trim().isNotEmpty) {
      _addOtherAllergy();
    }
    final weight = parseGrowthNumber(_weightController.text);
    final height = parseGrowthNumber(_heightController.text);
    if (weight == null || height == null || _birthDate == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final today = formatGrowthDate(DateTime.now());
    final profile = ChildProfile(
      name: _nameController.text.trim(),
      birthDate: _birthDateController.text,
      gender: _selectedGender,
      weight: weight.toString(),
      height: height.toString(),
      allergies: _selectedAllergies.toList(),
      lastUpdated: today,
      history: [
        GrowthRecord(date: today, weight: weight, height: height),
      ],
    );
    try {
      await ChildService().saveChildData(profile);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data gagal disimpan. Silakan coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: _saving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ItsSumi', style: AppTheme.bodySm),
              Text('Tambah data balita', style: AppTheme.headlineMd.copyWith(fontSize: 18)),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant),
          ),
        ),
        body: Form(
          key: _formKey,
          child: AbsorbPointer(
            absorbing: _saving,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryFixed,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Profil & pertumbuhan', style: AppTheme.labelMd.copyWith(color: AppTheme.primary)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Lengkapi data si kecil', style: AppTheme.headlineLgMobile),
                  const SizedBox(height: 6),
                  Text('Data ini membantu menyesuaikan rekomendasi menu dan mencatat pertumbuhan anak.', style: AppTheme.bodySm),
                  const SizedBox(height: 18),
                  GrowthFormCard(
                    title: 'Identitas si kecil',
                    icon: Icons.child_care,
                    children: [
                      GrowthFormField(
                        label: 'Nama lengkap balita *',
                        hint: 'Nama lengkap',
                        controller: _nameController,
                        validator: (value) => (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      GrowthFormField(
                        label: 'Tanggal lahir *',
                        hint: 'DD/MM/YYYY',
                        controller: _birthDateController,
                        readOnly: true,
                        icon: Icons.calendar_month_outlined,
                        onTap: _pickBirthDate,
                        validator: (_) => _birthDate == null ? 'Pilih tanggal lahir' : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _birthDate == null
                            ? 'Usia dihitung otomatis dari tanggal lahir.'
                            : 'Usia: ${CalculationHelper.calculateAge(_birthDateController.text)}',
                        style: AppTheme.bodySm,
                      ),
                      const SizedBox(height: 16),
                      Text('Jenis kelamin *', style: AppTheme.labelLg),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: ['Laki-laki', 'Perempuan'].map((gender) {
                          return ChoiceChip(
                            label: Text(gender),
                            avatar: Icon(gender == 'Laki-laki' ? Icons.male : Icons.female, size: 19),
                            selected: _selectedGender == gender,
                            selectedColor: AppTheme.primaryFixed,
                            backgroundColor: Colors.white,
                            onSelected: (_) => setState(() => _selectedGender = gender),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GrowthFormCard(
                    title: 'Pengukuran terkini',
                    icon: Icons.straighten,
                    children: [
                      GrowthFormPair(
                        first: GrowthFormField(
                          label: 'Berat badan *',
                          hint: '0.0',
                          unit: 'kg',
                          controller: _weightController,
                          numeric: true,
                          validator: (value) => validateGrowthNumber(value),
                        ),
                        second: GrowthFormField(
                          label: 'Tinggi badan *',
                          hint: '0.0',
                          unit: 'cm',
                          controller: _heightController,
                          numeric: true,
                          validator: (value) => validateGrowthNumber(value),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('Gunakan hasil pengukuran terbaru. Desimal boleh menggunakan koma atau titik.', style: AppTheme.bodySm),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GrowthFormCard(
                    title: 'Riwayat alergi makanan',
                    icon: Icons.health_and_safety_outlined,
                    children: [
                      Text('Pilih alergi yang diketahui. Informasi ini membantu penyaringan resep.', style: AppTheme.bodySm),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ..._allergyOptions.map((label) => FilterChip(
                            label: Text(label),
                            selected: _selectedAllergies.contains(label),
                            selectedColor: AppTheme.primaryFixed,
                            backgroundColor: Colors.white,
                            onSelected: (selected) => _toggleAllergy(label, selected),
                          )),
                          FilterChip(
                            label: const Text('Tidak ada alergi'),
                            selected: _noAllergies,
                            selectedColor: AppTheme.primaryFixed,
                            backgroundColor: Colors.white,
                            onSelected: (selected) => setState(() {
                              _noAllergies = selected;
                              if (selected) {
                                _selectedAllergies.clear();
                                _otherController.clear();
                              }
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GrowthFormField(
                        label: 'Alergi lain (opsional)',
                        hint: 'Masukkan nama alergi',
                        controller: _otherController,
                        onSubmitted: (_) => _addOtherAllergy(),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: _addOtherAllergy,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah'),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Alergi tambahan disimpan pada profil. Tetap periksa bahan dan kemungkinan kontaminasi silang pada setiap resep.', style: AppTheme.bodySm),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: GrowthFormActions(
          saving: _saving,
          label: 'Simpan & lanjutkan',
          onSave: _handleSave,
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }
}
