import 'package:flutter/material.dart';

import '../services/api_client.dart';

class ReauthDialog extends StatefulWidget {
  const ReauthDialog({
    super.key,
    required this.email,
    required this.authenticate,
  });

  final String email;
  final Future<String> Function(String password) authenticate;

  @override
  State<ReauthDialog> createState() => _ReauthDialogState();
}

class _ReauthDialogState extends State<ReauthDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_password.text.isEmpty) {
      setState(() => _error = 'Masukkan kata sandi.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final token = await widget.authenticate(_password.text);
      if (!mounted) return;
      _password.clear();
      setState(() => _busy = false);
      Navigator.pop(context, token);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.statusCode == 401 && error.fromServer
            ? 'Kata sandi salah atau akun tidak dapat digunakan.'
            : error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Gagal masuk kembali. Silakan coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_busy,
      child: AlertDialog(
        title: const Text('Masuk kembali'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sesi tidak berlaku. Isian tetap tersedia selama halaman ini dibuka.',
              ),
              const SizedBox(height: 14),
              Text(widget.email),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                enabled: !_busy,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  errorText: _error,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}
