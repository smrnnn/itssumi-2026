import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/child_api_service.dart';
import '../../services/child_service.dart';
import '../../services/growth_api_service.dart';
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

  final _measurementController = TextEditingController(
    text: formatGrowthDate(DateTime.now()),
  );

  final _auth = AuthService();

  ChildApiService? _childApi;
  GrowthApiService? _growthApi;

  String? _sessionToken;
  int? _childId;

  List<Map<String, dynamic>> _allergenOptions = [];

  final Set<int> _selectedAllergens = {};

  String _selectedGender = 'Laki-laki';
  String? _selectedPosition;

  DateTime? _birthDate;

  DateTime _measurementDate = DateUtils.dateOnly(DateTime.now());

  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;

  bool _noKnownAllergies = false;
  bool _uncertainAllergies = false;

  bool _creationAttempted = false;
  bool _alreadyCompleted = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ==========================================
  // MEMUAT DATA DARI FASTAPI
  // ==========================================

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });

    try {
      final token = await _auth.getToken();

      if (token == null || token.isEmpty) {
        throw const ApiException('Sesi berakhir. Silakan login kembali.');
      }

      final childApi = await ChildApiService.open();
      final growthApi = await GrowthApiService.open();

      if (await _auth.getToken() != token) {
        throw const ApiException('Sesi pengguna telah berubah.');
      }

      final allergens = await childApi.getAllergens();

      if (allergens.isEmpty ||
          allergens.any(
            (item) => item['id'] is! int || item['nama'] is! String,
          )) {
        throw const ApiException('Referensi alergen belum tersedia.');
      }

      final profile = await ChildService().getRemoteChildData();

      if (await _auth.getToken() != token) {
        throw const ApiException('Sesi pengguna telah berubah.');
      }

      if (!mounted) return;

      setState(() {
        _sessionToken = token;
        _childApi = childApi;
        _growthApi = growthApi;

        _allergenOptions = allergens;

        if (profile != null) {
          _childId = profile.id;
          _nameController.text = profile.name;
          _birthDateController.text = profile.birthDate;

          _birthDate = parseGrowthDate(profile.birthDate);
          _selectedGender = profile.gender;

          _selectedAllergens
            ..clear()
            ..addAll(profile.allergenIds);

          _alreadyCompleted = profile.hasMeasurement;
        }

        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _checkSession() async {
    if (_sessionToken == null || await _auth.getToken() != _sessionToken) {
      throw const ApiException(
        'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _measurementController.dispose();

    super.dispose();
  }

  // ==========================================
  // TANGGAL LAHIR
  // ==========================================

  Future<void> _pickBirthDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? today,
      firstDate: DateTime(today.year - 5, today.month, today.day),
      lastDate: today,
      helpText: 'Pilih tanggal lahir',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _birthDate = selected;
      _birthDateController.text = formatGrowthDate(selected);

      if (_measurementDate.isBefore(selected)) {
        _measurementDate = today;
        _measurementController.text = formatGrowthDate(today);
      }
    });
  }

  // ==========================================
  // TANGGAL PENGUKURAN
  // ==========================================

  Future<void> _pickMeasurementDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: _measurementDate,
      firstDate: _birthDate ?? DateTime(today.year - 5),
      lastDate: today,
      helpText: 'Pilih tanggal pengukuran',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _measurementDate = selected;

      _measurementController.text = formatGrowthDate(selected);
    });
  }

  // ==========================================
  // PILIH ALERGEN
  // ==========================================

  void _toggleAllergen(int id, bool selected) {
    setState(() {
      _noKnownAllergies = false;

      if (selected) {
        _selectedAllergens.add(id);
      } else {
        _selectedAllergens.remove(id);
      }
    });
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  int _ageMonths(DateTime birth, DateTime date) {
    return (date.year - birth.year) * 12 +
        date.month -
        birth.month -
        (date.day < birth.day ? 1 : 0);
  }

  bool _sameChild(Map<String, dynamic> child, DateTime birthDate) {
    final gender = _selectedGender == 'Laki-laki' ? 'L' : 'P';

    return child['nama'] == _nameController.text.trim() &&
        child['tanggal_lahir'] == ChildApiService.formatDate(birthDate) &&
        child['jenis_kelamin'] == gender;
  }

  // ==========================================
  // SIMPAN DATA KE DATABASE
  // ==========================================

  Future<void> _handleSave() async {
    if (_saving || _loading || _alreadyCompleted) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final birthDate = _birthDate;

    final weight = parseGrowthNumber(_weightController.text);

    final height = parseGrowthNumber(_heightController.text);

    final position = _selectedPosition;

    if (birthDate == null || weight == null || height == null) {
      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());

    final age = _ageMonths(birthDate, today);

    if (age < 0 || age > 59) {
      _message('Usia balita harus 0–59 bulan.');
      return;
    }

    final measurementAge = _ageMonths(birthDate, _measurementDate);

    if (_measurementDate.isBefore(birthDate) ||
        _measurementDate.isAfter(today) ||
        measurementAge < 0 ||
        measurementAge > 59) {
      _message('Tanggal pengukuran tidak valid.');
      return;
    }

    if (position == null) {
      _message('Pilih posisi pengukuran terlebih dahulu.');
      return;
    }

    if (_selectedAllergens.isEmpty &&
        !_noKnownAllergies &&
        !_uncertainAllergies) {
      _message('Lengkapi informasi alergi anak.');
      return;
    }

    final childApi = _childApi;
    final growthApi = _growthApi;

    if (childApi == null || growthApi == null) {
      _message('Layanan belum tersedia.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _saving = true);

    try {
      await _checkSession();

      // Periksa profil sebelum membuat data baru.
      var child = await childApi.getChild();

      if (!mounted) return;

      if (child == null) {
        if (_childId != null) {
          throw const ApiException('Profil anak sebelumnya tidak tersedia.');
        }

        _creationAttempted = true;

        child = await childApi.createChild(
          name: _nameController.text,
          birthDate: birthDate,
          gender: _selectedGender,
        );
      } else {
        // Hanya melanjutkan profil yang sudah dimuat
        // atau kemungkinan hasil penyimpanan sebelumnya.
        if (_childId == null && !_creationAttempted) {
          throw const ApiException(
            'Profil anak sudah tersedia. Kembali dan muat ulang.',
          );
        }
      }

      if (!mounted) return;

      final childId = child['id'];

      if (childId is! int || childId <= 0) {
        throw const ApiException('ID anak tidak valid.');
      }

      if ((_childId != null && _childId != childId) ||
          !_sameChild(child, birthDate)) {
        throw const ApiException('Profil anak berbeda. Muat ulang formulir.');
      }

      _childId = childId;

      await _checkSession();

      // Jangan membuat pengukuran awal kedua.
      final records = await growthApi.getRecords(childId);

      if (!mounted) return;

      if (records.isNotEmpty) {
        _message('Profil sudah memiliki catatan pengukuran.');

        setState(() => _saving = false);

        Navigator.pop(context, true);
        return;
      }

      // Simpan alergen yang tercatat pada referensi.
      await childApi.saveChildAllergies(
        childId: childId,
        allergenIds: _selectedAllergens.toList(),
      );

      await _checkSession();

      if (!mounted) return;

      // Periksa kembali jika ada pengukuran yang baru masuk.
      final latestRecords = await growthApi.getRecords(childId);

      if (!mounted) return;

      if (latestRecords.isNotEmpty) {
        _message('Catatan pertumbuhan sudah tersedia.');

        setState(() => _saving = false);

        Navigator.pop(context, true);
        return;
      }

      // Simpan pengukuran awal.
      await growthApi.createRecord(
        childId: childId,
        measurementDate: _measurementDate,
        weight: weight,
        height: height,
        position: position,
      );

      await _checkSession();

      if (!mounted) return;

      _message('Data balita berhasil disimpan.');

      setState(() => _saving = false);

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      _message(error.message);
    } catch (_) {
      _message(
        'Data belum berhasil disimpan sepenuhnya. '
        'Silakan coba kembali.',
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ==========================================
  // FORM IDENTITAS ANAK
  // ==========================================

  Widget _buildIdentity() {
    return GrowthFormCard(
      title: 'Identitas si kecil',
      icon: Icons.child_care,
      children: [
        GrowthFormField(
          label: 'Nama lengkap balita *',
          hint: 'Nama lengkap',
          controller: _nameController,
          readOnly: _childId != null,
          validator: (value) {
            final name = (value ?? '').trim();

            if (name.isEmpty) {
              return 'Nama wajib diisi';
            }

            if (name.length > 150) {
              return 'Nama maksimal 150 karakter';
            }

            return null;
          },
        ),

        const SizedBox(height: 16),

        GrowthFormField(
          label: 'Tanggal lahir *',
          hint: 'DD/MM/YYYY',
          controller: _birthDateController,
          readOnly: true,
          icon: Icons.calendar_month_outlined,
          onTap: _childId == null ? _pickBirthDate : null,
          validator: (_) => _birthDate == null ? 'Pilih tanggal lahir' : null,
        ),

        const SizedBox(height: 8),

        Text(
          _birthDate == null
              ? 'Usia dihitung otomatis.'
              : 'Usia: ${CalculationHelper.calculateAge(_birthDateController.text)}',
          style: AppTheme.bodySm,
        ),

        const SizedBox(height: 16),

        Text('Jenis kelamin *', style: AppTheme.labelLg),

        const SizedBox(height: 8),

        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: ['Laki-laki', 'Perempuan']
              .map(
                (gender) => ChoiceChip(
                  label: Text(gender),
                  avatar: Icon(
                    gender == 'Laki-laki' ? Icons.male : Icons.female,
                    size: 19,
                  ),
                  selected: _selectedGender == gender,
                  selectedColor: AppTheme.primaryFixed,
                  backgroundColor: Colors.white,
                  onSelected: _childId != null
                      ? null
                      : (_) {
                          setState(() {
                            _selectedGender = gender;
                          });
                        },
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // ==========================================
  // FORM PENGUKURAN
  // ==========================================

  Widget _buildMeasurement() {
    return GrowthFormCard(
      title: 'Pengukuran terkini',
      icon: Icons.straighten,
      children: [
        GrowthFormField(
          label: 'Tanggal pengukuran *',
          hint: 'Pilih tanggal',
          controller: _measurementController,
          readOnly: true,
          icon: Icons.calendar_month_outlined,
          onTap: _pickMeasurementDate,
        ),

        const SizedBox(height: 16),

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

        const SizedBox(height: 16),

        Text('Posisi pengukuran *', style: AppTheme.labelLg),

        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Terlentang'),
              selected: _selectedPosition == 'terlentang',
              selectedColor: AppTheme.primaryFixed,
              onSelected: (_) =>
                  setState(() => _selectedPosition = 'terlentang'),
            ),
            ChoiceChip(
              label: const Text('Berdiri'),
              selected: _selectedPosition == 'berdiri',
              selectedColor: AppTheme.primaryFixed,
              onSelected: (_) => setState(() => _selectedPosition = 'berdiri'),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          'Pilih posisi saat pengukuran benar-benar dilakukan.',
          style: AppTheme.bodySm,
        ),
      ],
    );
  }

  // ==========================================
  // FORM ALERGI DARI DATABASE
  // ==========================================

  Widget _buildAllergies() {
    return GrowthFormCard(
      title: 'Riwayat alergi makanan',
      icon: Icons.health_and_safety_outlined,
      children: [
        Text('Pilih alergi anak yang diketahui.', style: AppTheme.bodySm),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            ..._allergenOptions.map((allergen) {
              final id = allergen['id'] as int;
              final name = allergen['nama'] as String;

              return FilterChip(
                label: Text(name),
                selected: _selectedAllergens.contains(id),
                selectedColor: AppTheme.primaryFixed,
                backgroundColor: Colors.white,
                onSelected: (selected) {
                  _toggleAllergen(id, selected);
                },
              );
            }),

            FilterChip(
              label: const Text('Tidak ada alergi yang diketahui'),
              selected: _noKnownAllergies,
              selectedColor: AppTheme.primaryFixed,
              onSelected: (selected) {
                setState(() {
                  _noKnownAllergies = selected;

                  if (selected) {
                    _selectedAllergens.clear();
                    _uncertainAllergies = false;
                  }
                });
              },
            ),

            FilterChip(
              label: const Text('Alergi lain / belum diketahui'),
              selected: _uncertainAllergies,
              selectedColor: AppTheme.primaryFixed,
              onSelected: (selected) {
                setState(() {
                  _uncertainAllergies = selected;

                  if (selected) {
                    _noKnownAllergies = false;
                  }
                });
              },
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_uncertainAllergies)
          Text(
            'Alergi di luar daftar belum dapat disimpan. '
            'Jangan menganggap rekomendasi makanan aman '
            'sebelum seluruh alergi diperiksa.',
            style: AppTheme.bodySm.copyWith(color: AppTheme.error),
          ),

        const SizedBox(height: 8),

        Text(
          'Daftar kosong berarti belum ada alergen tercatat, '
          'bukan jaminan anak bebas alergi.',
          style: AppTheme.bodySm,
        ),
      ],
    );
  }

  // ==========================================
  // TAMPILAN FORM
  // ==========================================

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: AbsorbPointer(
        absorbing: _saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lengkapi data si kecil', style: AppTheme.headlineLgMobile),

              const SizedBox(height: 6),

              Text(
                'Data ini membantu mencatat pertumbuhan '
                'dan menyesuaikan pilihan menu anak.',
                style: AppTheme.bodySm,
              ),

              const SizedBox(height: 18),

              _buildIdentity(),

              const SizedBox(height: 16),

              _buildMeasurement(),

              const SizedBox(height: 16),

              _buildAllergies(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Gagal memuat data balita.',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadData,
                child: const Text('Coba lagi'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    if (_alreadyCompleted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 64,
                color: AppTheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Profil balita sudah tersedia.',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    return _buildForm();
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
              Text(
                'Tambah data balita',
                style: AppTheme.headlineMd.copyWith(fontSize: 18),
              ),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant),
          ),
        ),

        body: _buildBody(),

        bottomNavigationBar: _loading || _loadFailed || _alreadyCompleted
            ? null
            : GrowthFormActions(
                saving: _saving,
                label: 'Simpan & lanjutkan',
                onSave: _handleSave,
                onCancel: () => Navigator.pop(context),
              ),
      ),
    );
  }
}
