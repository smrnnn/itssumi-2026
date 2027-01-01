import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/child_service.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/growth_api_service.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_form_widgets.dart';
import '../../widgets/compact_form_widgets.dart';
import '../../widgets/reauth_dialog.dart';

class UpdateGrowthScreen extends StatefulWidget {
  final int? recordId;
  final int? expectedChildId;
  const UpdateGrowthScreen({super.key, this.recordId, this.expectedChildId});

  @override
  State<UpdateGrowthScreen> createState() => _UpdateGrowthScreenState();
}

class _UpdateGrowthScreenState extends State<UpdateGrowthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String? _selectedFacility;
  DateTime? _measurementDate;
  ChildProfile? _existingProfile;

  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;
  bool _uncertainSave = false;
  bool _sessionExpired = false;

  int? _userId;
  String? _userEmail;
  String? _selectedPosition;
  String? _sessionToken;
  GrowthApiService? _growthApi;
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    try {
      final token = await _auth.getToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('Sesi berakhir. Silakan login kembali.');
      }

      final user = await _auth.getCurrentUser();
      if (user == null ||
          user['id'] is! int ||
          user['email'] is! String ||
          await _auth.getToken() != token) {
        throw const ApiException(
          'Sesi berakhir atau berubah.',
          statusCode: 401,
        );
      }

      final growthApi = await GrowthApiService.open();
      if (await _auth.getToken() != token) {
        throw const ApiException('Sesi pengguna berubah.');
      }

      final profile = await ChildService().getRemoteChildData();
      final childId = profile?.id;
      if (childId == null ||
          (widget.expectedChildId != null &&
              widget.expectedChildId != childId)) {
        throw const ApiException('Profil berubah.');
      }
      final recordId = widget.recordId;
      if (recordId != null) {
        final data = await growthApi.getRecord(
          childId: childId,
          recordId: recordId,
        );
        final record = GrowthRecord.fromApi(data);
        if (record.id != recordId || record.childId != childId) {
          throw const FormatException('Pengukuran tidak sesuai.');
        }
        if (!mounted) return;
        final date = DateTime.parse(data['tanggal_pengukuran'] as String);
        _measurementDate = date;
        _dateController.text = formatGrowthDate(date);
        _selectedPosition = record.position;
        _selectedFacility = record.facility.trim().isEmpty
            ? null
            : record.facility.trim();
        _weightController.text = record.weight.toString();
        _heightController.text = record.height.toString();
      }
      if (await _auth.getToken() != token) {
        throw const ApiException('Sesi pengguna berubah.');
      }

      if (!mounted) return;
      setState(() {
        _growthApi = growthApi;
        _userId = user['id'] as int;
        _userEmail = user['email'] as String;
        _sessionExpired = false;
        _sessionToken = token;
        _existingProfile = profile;
        _loading = false;
        _loadFailed = false;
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _renewSession() async {
    if (_saving || _uncertainSave) return;
    final previousToken = _sessionToken;
    final userId = _userId;
    final email = _userEmail;
    if (previousToken == null || userId == null || email == null) {
      _message('Identitas sesi belum tersedia. Buka ulang halaman.');
      return;
    }

    setState(() => _saving = true);
    try {
      final current = await _auth.getToken();
      if (!mounted) return;
      if (current != null && current != previousToken) {
        _message('Sesi akun berubah. Buka ulang halaman.');
        return;
      }

      final token = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ReauthDialog(
          email: email,
          authenticate: (password) => _auth.reauthenticate(
            previousToken: previousToken,
            userId: userId,
            email: email,
            password: password,
          ),
        ),
      );

      if (!mounted || token == null) return;
      _sessionToken = token;
      final growthApi = await GrowthApiService.open();
      if (!mounted) return;
      final active = await _auth.getToken();
      if (!mounted) return;
      if (active != token) {
        throw const ApiException('Sesi akun berubah. Buka ulang halaman.');
      }

      setState(() {
        _growthApi = growthApi;
        _sessionExpired = false;
      });
      _message('Berhasil masuk. Periksa isian, lalu tekan Simpan catatan.');
    } on ApiException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted) _message('Gagal memperbarui sesi. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleSave() async {
    if (_saving || _loading || _uncertainSave) return;
    if (_sessionExpired) {
      await _renewSession();
      return;
    }

    final profile = _existingProfile;
    final childId = profile?.id;
    final growthApi = _growthApi;
    if (profile == null || childId == null || growthApi == null) {
      _message('Profil belum tersedia. Muat ulang halaman.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedPosition == null) {
      _message('Pilih posisi saat anak diukur.');
      return;
    }
    final date = _measurementDate;
    final weight = parseGrowthNumber(_weightController.text);
    final height = parseGrowthNumber(_heightController.text);
    if (date == null || weight == null || height == null) return;

    final birthDate = parseGrowthDate(profile.birthDate);
    final today = DateUtils.dateOnly(DateTime.now());
    if (birthDate == null || date.isBefore(birthDate) || date.isAfter(today)) {
      _message('Tanggal pengukuran tidak valid.');
      return;
    }
    final months =
        (date.year - birthDate.year) * 12 +
        date.month -
        birthDate.month -
        (date.day < birthDate.day ? 1 : 0);
    if (months < 0 || months > 59) {
      _message('Usia saat pengukuran harus 0–59 bulan.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    var requestStarted = false;
    try {
      final activeToken = await _auth.getToken();
      if (!mounted) return;
      if (activeToken == null || activeToken.isEmpty) {
        setState(() => _sessionExpired = true);
        _message('Sesi berakhir. Masuk kembali untuk menyimpan isian.');
        return;
      }
      if (_sessionToken == null || activeToken != _sessionToken) {
        _message('Sesi akun berubah. Buka ulang halaman.');
        return;
      }

      requestStarted = true;
      if (widget.recordId == null) {
        await growthApi.createRecord(
          childId: childId,
          measurementDate: date,
          weight: weight,
          height: height,
          position: _selectedPosition,
          facility: _selectedFacility,
        );
      } else {
        await growthApi.updateRecord(
          recordId: widget.recordId!,
          childId: childId,
          measurementDate: date,
          weight: weight,
          height: height,
          position: _selectedPosition,
          facility: _selectedFacility,
        );
      }

      if (!mounted) return;
      _message('Data tumbuh kembang berhasil disimpan!');
      setState(() => _saving = false);
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      final code = error.statusCode;
      if (requestStarted && code == 401 && error.fromServer) {
        setState(() => _sessionExpired = true);
        _message('Sesi berakhir. Masuk kembali untuk menyimpan isian.');
      } else if (requestStarted &&
          (code == null || code >= 500 || code == 401)) {
        setState(() => _uncertainSave = true);
        _message('Penyimpanan belum dapat dikonfirmasi. Periksa riwayat.');
      } else {
        _message(error.message);
      }
    } catch (_) {
      if (!mounted) return;
      if (requestStarted) {
        setState(() => _uncertainSave = true);
      }
      _message('Penyimpanan belum dapat dikonfirmasi. Periksa riwayat.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildProfile(ChildProfile child) => FormChildBanner(
    name: child.name,
    subtitle:
        '${CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
  );

  Widget _buildForm(ChildProfile child) {
    return Form(
      key: _formKey,
      child: AbsorbPointer(
        absorbing: _saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfile(child),
              const SizedBox(height: 16),
              if (_sessionExpired) ...[
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Sesi tidak berlaku. Isian belum dikirim ulang. '
                      'Masuk kembali menggunakan akun yang sama.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              GrowthFormCard(
                title: 'Hasil pengukuran',
                icon: Icons.straighten,
                children: [
                  GrowthFormField(
                    label: 'Tanggal pengukuran *',
                    hint: 'Pilih tanggal',
                    controller: _dateController,
                    readOnly: true,
                    icon: Icons.calendar_month_outlined,
                    onTap: _pickDate,
                    validator: (_) => _measurementDate == null
                        ? 'Pilih tanggal pengukuran'
                        : null,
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
                  Text('Posisi saat diukur *', style: AppTheme.labelLg),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Terlentang'),
                        selected: _selectedPosition == 'terlentang',
                        selectedColor: AppTheme.primaryFixed,
                        backgroundColor: Colors.white,
                        onSelected: (selected) => setState(
                          () => _selectedPosition = selected
                              ? 'terlentang'
                              : null,
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Berdiri'),
                        selected: _selectedPosition == 'berdiri',
                        selectedColor: AppTheme.primaryFixed,
                        backgroundColor: Colors.white,
                        onSelected: (selected) => setState(
                          () => _selectedPosition = selected ? 'berdiri' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih sesuai posisi anak saat diukur.',
                    style: AppTheme.bodySm,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GrowthFormCard(
                title: 'Tempat pengukuran',
                icon: Icons.location_on_outlined,
                children: [
                  Text('Opsional', style: AppTheme.labelLg),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children:
                        {
                              'Posyandu',
                              'Puskesmas',
                              'Rumah',
                              'Dokter Anak',
                              ?_selectedFacility,
                            }
                            .map(
                              (facility) => ChoiceChip(
                                label: Text(facility),
                                selected: _selectedFacility == facility,
                                selectedColor: AppTheme.primaryFixed,
                                backgroundColor: Colors.white,
                                onSelected: (selected) => setState(
                                  () => _selectedFacility = selected
                                      ? facility
                                      : null,
                                ),
                              ),
                            )
                            .toList(),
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
      canPop: !_saving && !_uncertainSave,
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: _saving
                ? null
                : () => Navigator.pop(context, _uncertainSave),
            icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primary),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ItsSumi', style: AppTheme.bodySm),
              Text(
                widget.recordId == null
                    ? 'Catat pengukuran'
                    : 'Koreksi pengukuran',
                style: AppTheme.headlineMd.copyWith(fontSize: 17),
              ),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant),
          ),
        ),
        body: _uncertainSave
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Penyimpanan belum dapat dikonfirmasi.',
                        style: AppTheme.headlineMd,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Periksa riwayat sebelum membuat catatan baru '
                        'agar pengukuran tidak tercatat dua kali.',
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyMd,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Kembali dan muat ulang'),
                      ),
                    ],
                  ),
                ),
              )
            : _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : child == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _loadFailed
                            ? 'Gagal memuat profil balita.'
                            : 'Belum ada profil balita.',
                        style: AppTheme.headlineMd,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      if (_loadFailed)
                        FilledButton(
                          onPressed: () {
                            setState(() => _loading = true);
                            _loadExistingData();
                          },
                          child: const Text('Coba lagi'),
                        ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Kembali'),
                      ),
                    ],
                  ),
                ),
              )
            : _buildForm(child),
        bottomNavigationBar: _uncertainSave || _loading || child == null
            ? null
            : CompactFormFooter(
                saving: _saving,
                label: _sessionExpired ? 'Masuk kembali' : 'Simpan pengukuran',
                onSave: _handleSave,
              ),
      ),
    );
  }
}
