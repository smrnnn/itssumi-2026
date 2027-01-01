import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/child_profile.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/child_api_service.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/compact_form_widgets.dart';
import '../../widgets/growth_form_widgets.dart';
import '../auth/login_screen.dart';

enum _Edit {
  name('Edit nama orang tua'),
  password('Ubah kata sandi'),
  child('Edit data anak'),
  allergies('Edit alergi');

  const _Edit(this.title);
  final String title;
}

class ProfilScreen extends StatefulWidget {
  final bool hasData;
  final ChildProfile? childData;
  final Function(int) onSwitchTab;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;
  const ProfilScreen({
    super.key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _auth = AuthService();
  late Future<Map<String, dynamic>?> _account;

  @override
  void initState() {
    super.initState();
    _account = _auth.getCurrentUser();
  }

  void _login() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _edit(_Edit mode, int userId) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _Editor(
          mode: mode,
          userId: userId,
          childId: widget.childData?.id,
          childPreview: widget.childData,
        ),
      ),
    );
    if (!mounted || result != true) {
      return;
    }
    final password = mode == _Edit.password;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          password
              ? 'Kata sandi diubah. Silakan masuk kembali.'
              : 'Perubahan tersimpan.',
        ),
      ),
    );
    if (password) {
      _login();
      return;
    }
    widget.onDataUpdated();
  }

  Widget _surfaceCard(Widget content) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.outlineVariant),
    ),
    child: content,
  );

  String _birthLabel(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return value;
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[0]);
    if (month == null || month < 1 || month > 12 || day == null) {
      return value;
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '$day ${months[month - 1]} ${parts[2]}';
  }

  Widget _identityField(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTheme.bodySm.copyWith(color: Colors.white70)),
      const SizedBox(height: 5),
      Text(value, style: AppTheme.labelLg.copyWith(color: Colors.white)),
    ],
  );

  Widget _childCard(ChildProfile child, int id) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff3048ac), Color(0xff4965d5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.child_care_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: AppTheme.headlineLgMobile.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    CalculationHelper.calculateAge(child.birthDate),
                    style: AppTheme.bodySm.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Edit data anak',
              onPressed: () => _edit(_Edit.child, id),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: Colors.white24),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _identityField(
                'Tanggal lahir',
                _birthLabel(child.birthDate),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _identityField('Jenis kelamin', child.gender)),
          ],
        ),
      ],
    ),
  );

  Widget _allergyCard(ChildProfile child, int id) => _surfaceCard(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.favorite_border_rounded, color: AppTheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text('Alergi makanan', style: AppTheme.headlineMd)),
            TextButton(
              onPressed: () => _edit(_Edit.allergies, id),
              child: const Text('Edit'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (child.allergies.isEmpty)
          Text('Belum ada alergi tercatat', style: AppTheme.bodyMd)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final allergy in child.allergies)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.tertiaryFixed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    allergy,
                    style: AppTheme.labelMd.copyWith(
                      color: AppTheme.onTertiaryFixed,
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 10),
        Text(
          child.allergies.isEmpty
              ? 'Periksa daftar alergi sebelum meminta rekomendasi.'
              : 'Digunakan untuk menyaring rekomendasi menu anak.',
          style: AppTheme.bodySm,
        ),
      ],
    ),
  );

  Widget _accountCard(Map<String, dynamic> user, int id) => _surfaceCard(
    Column(
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: AppTheme.primaryFixed,
              child: Icon(
                Icons.person_outline_rounded,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user['name'] as String, style: AppTheme.labelLg),
                  const SizedBox(height: 4),
                  Text(user['email'] as String, style: AppTheme.bodySm),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit nama orang tua',
              icon: const Icon(Icons.edit_outlined, color: AppTheme.primary),
              onPressed: () => _edit(_Edit.name, id),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Divider(height: 1, color: AppTheme.outlineVariant),
        const SizedBox(height: 4),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.lock_outline, color: AppTheme.primary),
          title: Text('Ubah kata sandi', style: AppTheme.labelLg),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.outline,
          ),
          onTap: () => _edit(_Edit.password, id),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final child = widget.childData;
    return FutureBuilder<Map<String, dynamic>?>(
      future: _account,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final user = snapshot.data;
        final id = user?['id'];
        if (user == null || id is! int) {
          final expired = !snapshot.hasError && user == null;
          return Center(
            child: TextButton(
              onPressed: expired ? _login : widget.onDataUpdated,
              child: Text(
                expired
                    ? 'Sesi berakhir. Masuk kembali'
                    : 'Profil gagal dimuat. Coba lagi',
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            if (widget.hasData && child != null) ...[
              _childCard(child, id),
              const SizedBox(height: 14),
              _allergyCard(child, id),
            ] else
              _surfaceCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.child_care_rounded,
                      color: AppTheme.primary,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Profil anak belum tersedia',
                      style: AppTheme.headlineMd,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: widget.onAddData,
                      child: const Text('Tambah profil anak'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Text('Akun orang tua', style: AppTheme.headlineMd),
            const SizedBox(height: 10),
            _accountCard(user, id),
          ],
        );
      },
    );
  }
}

class _Editor extends StatefulWidget {
  final _Edit mode;
  final int userId;
  final int? childId;
  final ChildProfile? childPreview;
  const _Editor({
    required this.mode,
    required this.userId,
    this.childId,
    this.childPreview,
  });
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _auth = AuthService();
  final _name = TextEditingController();
  final _old = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  late String _token;
  late ChildApiService _api;
  DateTime? _birth;
  String? _gender;
  List<Map<String, dynamic>> _choices = [];
  final _selected = <int>{};
  bool _loaded = false, _saving = false, _confirmedEmpty = false;
  String? _email;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _old, _next, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _check() async {
    if (await _auth.getToken() != _token) {
      throw const ApiException('Sesi berubah. Buka ulang profil.');
    }
  }

  Future<void> _load() async {
    try {
      final token = await _auth.getToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('Silakan masuk kembali.');
      }
      _token = token;
      final user = await _auth.getCurrentUser();
      if (user == null || user['id'] != widget.userId) {
        throw const ApiException('Silakan masuk kembali.');
      }
      await _check();
      String name = user['name'] as String;
      if (widget.mode == _Edit.child || widget.mode == _Edit.allergies) {
        final id = widget.childId;
        if (id == null) {
          throw const ApiException('Profil anak belum tersedia.');
        }
        _api = await ChildApiService.open();
        await _check();
        if (widget.mode == _Edit.child) {
          final data = await _api.getChildDetail(id);
          if (data['id'] != id ||
              !const {'L', 'P'}.contains(data['jenis_kelamin'])) {
            throw const FormatException();
          }
          name = data['nama'] as String;
          _gender = data['jenis_kelamin'] as String;
          _birth = DateTime.parse(data['tanggal_lahir'] as String);
        } else {
          _choices = await _api.getAllergens();
          final active = await _api.getChildAllergies(id);
          _selected.addAll(active.map((e) => e['id'] as int));
          if (_choices.isEmpty ||
              !_choices
                  .map((e) => e['id'] as int)
                  .toSet()
                  .containsAll(_selected)) {
            throw const ApiException(
              'Daftar alergi belum lengkap. Coba lagi nanti.',
            );
          }
        }
      }
      if (!mounted) {
        return;
      }
      _name.text = name;
      setState(() {
        _email = user['email'] is String ? user['email'] as String : null;
        _loaded = true;
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is ApiException
              ? e.message
              : 'Data gagal dimuat. Buka ulang profil.',
        );
      }
    }
  }

  Future<void> _pick() async {
    final birth = _birth!;
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: birth,
      firstDate: DateTime(
        birth.year < now.year - 5 ? birth.year : now.year - 5,
      ),
      lastDate: now,
    );
    if (mounted && result != null) {
      setState(() => _birth = result);
    }
  }

  Future<void> _save() async {
    if (_saving || !_loaded) {
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await _check();
      if (!mounted) {
        return;
      }
      final name = _name.text.trim();
      if ((widget.mode == _Edit.child || widget.mode == _Edit.name) &&
          name.isEmpty) {
        throw const ApiException('Nama wajib diisi.');
      }
      switch (widget.mode) {
        case _Edit.name:
          await _auth.updateName(_token, name);
          break;
        case _Edit.password:
          if (_old.text.isEmpty ||
              _next.text.runes.length < 8 ||
              utf8.encode(_next.text).length > 72) {
            throw const ApiException(
              'Isi kata sandi lama dan gunakan kata sandi baru minimal 8 karakter, maksimal 72 byte.',
            );
          }
          if (_old.text == _next.text) {
            throw const ApiException('Gunakan kata sandi yang berbeda.');
          }
          if (_next.text != _confirm.text) {
            throw const ApiException('Konfirmasi kata sandi tidak cocok.');
          }
          await _auth.changePassword(
            _token,
            _old.text,
            _next.text,
            _confirm.text,
          );
          break;
        case _Edit.child:
          await _api.updateChild(
            childId: widget.childId!,
            name: name,
            birthDate: _birth!,
            gender: _gender!,
          );
          break;
        case _Edit.allergies:
          if (_selected.isEmpty && !_confirmedEmpty) {
            throw const ApiException(
              'Konfirmasi daftar alergi kosong terlebih dahulu.',
            );
          }
          await _api.saveChildAllergies(
            childId: widget.childId!,
            allergenIds: _selected.toList(),
          );
          break;
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _error = 'Periksa data di profil sebelum mencoba lagi.';
        if (e is ApiException) {
          _error = e.message;
          if (e.statusCode == 400 && widget.mode == _Edit.password) {
            _error = 'Kata sandi lama salah.';
          }
          if (e.statusCode == 422 && widget.mode == _Edit.child) {
            _error =
                'Periksa nama dan tanggal lahir terhadap riwayat pengukuran.';
          }
        }
      });
    }
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool secret = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTheme.labelLg),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          obscureText: secret,
          autocorrect: !secret,
          enableSuggestions: !secret,
          style: AppTheme.bodyMd,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _editCard() {
    switch (widget.mode) {
      case _Edit.name:
        return GrowthFormCard(
          title: 'Akun orang tua',
          icon: Icons.person_outline_rounded,
          children: [
            _field('Nama orang tua *', _name),
            if (_email != null) ...[
              Text('Email', style: AppTheme.labelLg),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.outlineVariant),
                ),
                child: Text(_email!, style: AppTheme.bodyMd),
              ),
            ],
          ],
        );
      case _Edit.password:
        return GrowthFormCard(
          title: 'Kata sandi',
          icon: Icons.lock_outline,
          children: [
            _field('Kata sandi lama *', _old, secret: true),
            _field('Kata sandi baru *', _next, secret: true),
            _field('Ulangi kata sandi baru *', _confirm, secret: true),
            Text(
              'Setelah disimpan, masuk kembali di semua perangkat.',
              style: AppTheme.bodySm,
            ),
          ],
        );
      case _Edit.child:
        final birth = _birth!;
        return GrowthFormCard(
          title: 'Data anak',
          icon: Icons.child_care_rounded,
          children: [
            _field('Nama anak *', _name),
            Text('Tanggal lahir *', style: AppTheme.labelLg),
            const SizedBox(height: 7),
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppTheme.outlineVariant),
              ),
              child: ListTile(
                dense: true,
                title: Text(
                  '${birth.day}/${birth.month}/${birth.year}',
                  style: AppTheme.bodyMd,
                ),
                trailing: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppTheme.primary,
                ),
                onTap: _pick,
              ),
            ),
            const SizedBox(height: 14),
            Text('Jenis kelamin *', style: AppTheme.labelLg),
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in ['L', 'P'])
                  ChoiceChip(
                    label: Text(code == 'L' ? 'Laki-laki' : 'Perempuan'),
                    selected: _gender == code,
                    selectedColor: AppTheme.primaryFixed,
                    backgroundColor: Colors.white,
                    onSelected: (_) => setState(() => _gender = code),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Usia dihitung otomatis dari tanggal lahir.',
              style: AppTheme.bodySm,
            ),
          ],
        );
      case _Edit.allergies:
        return GrowthFormCard(
          title: 'Alergi makanan',
          icon: Icons.favorite_border_rounded,
          children: [
            Text(
              'Pilih alergi makanan yang diketahui.',
              style: AppTheme.bodySm,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in _choices)
                  FilterChip(
                    label: Text(item['nama'] as String),
                    selected: _selected.contains(item['id']),
                    selectedColor: AppTheme.primaryFixed,
                    backgroundColor: Colors.white,
                    onSelected: (value) => setState(() {
                      _confirmedEmpty = false;
                      if (value) {
                        _selected.add(item['id'] as int);
                      } else {
                        _selected.remove(item['id']);
                      }
                    }),
                  ),
              ],
            ),
            if (_selected.isEmpty) ...[
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Simpan daftar alergi kosong'),
                value: _confirmedEmpty,
                onChanged: (v) => setState(() => _confirmedEmpty = v == true),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Daftar kosong berarti belum ada alergi tercatat.',
              style: AppTheme.bodySm,
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.childPreview;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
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
              Text(widget.mode.title, style: AppTheme.headlineMd),
            ],
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppTheme.outlineVariant),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: AbsorbPointer(
            absorbing: _saving,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                if (!_loaded && _error == null) const LinearProgressIndicator(),
                if (_loaded) ...[
                  if (child != null &&
                      child.id == widget.childId &&
                      (widget.mode == _Edit.child ||
                          widget.mode == _Edit.allergies)) ...[
                    FormChildBanner(
                      name: child.name,
                      subtitle:
                          '${CalculationHelper.calculateAge(child.birthDate)} · ${child.gender}',
                    ),
                    const SizedBox(height: 12),
                  ],
                  _editCard(),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _loaded
            ? CompactFormFooter(saving: _saving, label: 'Simpan', onSave: _save)
            : null,
      ),
    );
  }
}
