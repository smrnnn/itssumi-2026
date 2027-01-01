import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class CompactFormFooter extends StatelessWidget {
  const CompactFormFooter({
    super.key,
    required this.saving,
    required this.label,
    required this.onSave,
  });

  final bool saving;
  final String label;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppTheme.outlineVariant)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: saving ? null : onSave,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label, textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

class FormChildBanner extends StatelessWidget {
  const FormChildBanner({
    super.key,
    required this.name,
    required this.subtitle,
  });

  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff3048ac), Color(0xff4965d5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 21,
          backgroundColor: Colors.white,
          child: Icon(Icons.child_care_rounded, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTheme.headlineMd.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: AppTheme.bodySm.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
