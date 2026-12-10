import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/child_service.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_form_widgets.dart';

class UpdateGrowthScreen extends StatefulWidget {
  const UpdateGrowthScreen({super.key});

  @override
  State<UpdateGrowthScreen> createState() => _UpdateGrowthScreenState();
}

class _UpdateGrowthScreenState extends State<UpdateGrowthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _notesController = TextEditingController();
  final _selectedConditions = <String>{};
  String? _selectedFacility;
  DateTime? _measurementDate;
  ChildProfile? _existingProfile;
  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    try {
      final profile = await ChildService().getChildData();
      if (!mounted) return;
      setState(() {
        _existingProfile = profile;
        _loading = false;
        _loadFailed = false;
        if (profile != null) {
          _weightController.text = profile.weight;
          _heightController.text = profile.height;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final birthDate = parseGrowthDate(_existingProfile?.birthDate ?? '');
    final firstDate = birthDate != null && !birthDate.isAfter(today)
        ? birthDate
        : DateTime(2020);
    final picked = await showDatePicker(
      context: context,
      initialDate: _measurementDate ?? today,
      firstDate: firstDate,
      lastDate: today,
      helpText: 'Pilih tanggal pemeriksaan',
    );
    if (!mounted || picked == null) return;
    setState(() {
      _measurementDate = picked;
      _dateController.text = formatGrowthDate(picked);
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleSave() async {
    if (_saving || _loading || _existingProfile == null) return;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    if (_selectedFacility == null) {
      _message('Pilih tempat pengukuran terlebih dahulu.');
      return;
    }
    final date = _measurementDate;
    final weight = parseGrowthNumber(_weightController.text);
    final height = parseGrowthNumber(_heightController.text);
    if (date == null || weight == null || height == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      final old = await ChildService().getChildData();
      if (!mounted) return;
      if (old == null) {
        _message('Profil balita tidak ditemukan. Kembali dan tambahkan profil.');
        return;
      }
      final birthDate = parseGrowthDate(old.birthDate);
      if (birthDate != null && date.isBefore(birthDate)) {
        _message('Tanggal pengukuran tidak boleh sebelum tanggal lahir.');
        return;
      }
      final dateText = formatGrowthDate(date);
      final record = GrowthRecord(
        date: dateText,
        weight: weight,
        height: height,
        note: _notesController.text.trim(),
        conditions: _selectedConditions.toList(),
        facility: _selectedFacility!,
      );
      final history = [...old.history, record];

      // Catatan lama tetap boleh ditambahkan, tetapi ringkasan profil
      // harus menampilkan hasil pengukuran dengan tanggal paling baru.
      var latestDate = parseGrowthDate(old.lastUpdated);
      var latestWeight = old.weight;
      var latestHeight = old.height;
      var latestLabel = old.lastUpdated;
      for (final entry in history) {
        final entryDate = parseGrowthDate(entry.date);
        if (entryDate != null &&
            (latestDate == null || !entryDate.isBefore(latestDate))) {
          latestDate = entryDate;
          latestWeight = entry.weight.toString();
          latestHeight = entry.height.toString();
          latestLabel = entry.date;
        }
      }
      final updated = ChildProfile(
        name: old.name,
        birthDate: old.birthDate,
        gender: old.gender,
        weight: latestWeight,
        height: latestHeight,
        allergies: old.allergies,
        lastUpdated: latestLabel,
        history: history,
      );
      await ChildService().saveChildData(updated);
      if (!mounted) return;
      _message('Data tumbuh kembang berhasil disimpan!');
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      _message('Data gagal disimpan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildProfile(ChildProfile child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.primaryFixed,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.child_care, size: 34, color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(child.name, style: AppTheme.headlineMd),
                const SizedBox(height: 5),
                Text('${CalculationHelper.calculateAge(child.birthDate)} • ${child.gender}', style: AppTheme.bodySm),
                const SizedBox(height: 5),
                Text('Pengukuran terakhir: ${child.lastUpdated}', style: AppTheme.bodySm),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9DB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Status gizi belum dinilai',
                    style: AppTheme.labelMd.copyWith(color: const Color(0xFF745A15)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(ChildProfile child) {
    return Form(
      key: _formKey,
      child: AbsorbPointer(
        absorbing: _saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Catat tumbuh kembang', style: AppTheme.headlineLgMobile),
              const SizedBox(height: 5),
              Text('Pemeriksaan rutin Posyandu & klinik', style: AppTheme.bodySm),
              const SizedBox(height: 16),
              _buildProfile(child),
              const SizedBox(height: 16),
              GrowthFormCard(
                title: 'Jadwal & lokasi pengukuran',
                icon: Icons.event_note,
                children: [
                  GrowthFormField(
                    label: 'Tanggal pemeriksaan *',
                    hint: 'Pilih tanggal',
                    controller: _dateController,
                    readOnly: true,
                    icon: Icons.calendar_month_outlined,
                    onTap: _pickDate,
                    validator: (_) => _measurementDate == null ? 'Pilih tanggal pemeriksaan' : null,
                  ),
                  const SizedBox(height: 16),
                  Text('Tempat pengukuran / fasilitas *', style: AppTheme.labelLg),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['Posyandu Melati', 'Puskesmas', 'Rumah', 'Dokter Anak']
                        .map((facility) => ChoiceChip(
                      label: Text(facility),
                      selected: _selectedFacility == facility,
                      selectedColor: AppTheme.primaryFixed,
                      backgroundColor: Colors.white,
                      onSelected: (_) => setState(() => _selectedFacility = facility),
                    )).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GrowthFormCard(
                title: 'Antropometri balita',
                icon: Icons.straighten,
                children: [
                  Text('Isi hasil pengukuran fisik pada tanggal yang dipilih.', style: AppTheme.bodySm),
                  const SizedBox(height: 12),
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
                      label: 'Panjang/tinggi badan *',
                      hint: '0.0',
                      unit: 'cm',
                      controller: _heightController,
                      numeric: true,
                      validator: (value) => validateGrowthNumber(value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GrowthFormCard(
                title: 'Kondisi & catatan khusus',
                icon: Icons.edit_note_rounded,
                children: [
                  Text('Kondisi si kecil saat ini (opsional)', style: AppTheme.labelLg),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['Sehat Ceria', 'Sedang Batuk/Flu', 'Nafsu Makan Turun', 'Tumbuh Gigi']
                        .map((condition) => FilterChip(
                      label: Text(condition),
                      selected: _selectedConditions.contains(condition),
                      selectedColor: AppTheme.primaryFixed,
                      backgroundColor: Colors.white,
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _selectedConditions.add(condition);
                        } else {
                          _selectedConditions.remove(condition);
                        }
                      }),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),
                  GrowthFormField(
                    label: 'Catatan tambahan orang tua',
                    hint: 'Misal: makan lahap, tidur teratur...',
                    controller: _notesController,
                    maxLines: 4,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = _existingProfile;
    return PopScope<Object?>(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: _saving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ItsSumi', style: AppTheme.bodySm),
              Text('Catat tumbuh kembang', style: AppTheme.headlineMd.copyWith(fontSize: 17)),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : child == null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadFailed ? 'Gagal memuat profil balita.' : 'Belum ada profil balita.', style: AppTheme.headlineMd, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                if (_loadFailed)
                  FilledButton(
                    onPressed: () {
                      setState(() => _loading = true);
                      _loadExistingData();
                    },
                    child: const Text('Coba lagi'),
                  ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali')),
              ],
            ),
          ),
        )
            : _buildForm(child),
        bottomNavigationBar: _loading || child == null
            ? null
            : GrowthFormActions(
          saving: _saving,
          label: 'Simpan catatan',
          onSave: _handleSave,
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }
}
