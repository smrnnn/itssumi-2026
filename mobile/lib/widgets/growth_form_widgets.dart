import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GrowthFormCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const GrowthFormCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.primaryFixed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: AppTheme.headlineMd),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }
}

class GrowthFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? unit;
  final IconData? icon;
  final bool readOnly;
  final bool numeric;
  final int maxLines;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final void Function(String)? onSubmitted;

  const GrowthFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.unit,
    this.icon,
    this.readOnly = false,
    this.numeric = false,
    this.maxLines = 1,
    this.onTap,
    this.validator,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : maxLines > 1
              ? TextInputType.multiline
              : TextInputType.text,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          style: AppTheme.bodyMd,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTheme.bodySm,
            suffixText: unit,
            suffixIcon: icon == null ? null : Icon(icon, color: AppTheme.primary),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            border: border(AppTheme.outlineVariant),
            enabledBorder: border(AppTheme.outlineVariant),
            focusedBorder: border(AppTheme.primary, 1.6),
            errorBorder: border(AppTheme.error),
            focusedErrorBorder: border(AppTheme.error, 1.6),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}

class GrowthFormPair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const GrowthFormPair({super.key, required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 270 ||
            MediaQuery.textScalerOf(context).scale(14) > 19) {
          return Column(
            children: [first, const SizedBox(height: 14), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class GrowthFormActions extends StatelessWidget {
  final bool saving;
  final String label;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const GrowthFormActions({
    super.key,
    required this.saving,
    required this.label,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: saving ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.outlineVariant),
                  shape: shape,
                  padding: const EdgeInsets.all(12),
                ),
                child: const Text('Batal', textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: saving ? null : onSave,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: shape,
                  padding: const EdgeInsets.all(12),
                ),
                child: saving
                    ? const SizedBox(
                  width: 21, height: 21,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(label, textAlign: TextAlign.center)),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double? parseGrowthNumber(String? value) {
  final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  return number != null && number.isFinite && number > 0 ? number : null;
}

String? validateGrowthNumber(String? value, {bool optional = false}) {
  if ((value ?? '').trim().isEmpty) return optional ? null : 'Wajib diisi';
  return parseGrowthNumber(value) == null ? 'Isi angka positif' : null;
}

String formatGrowthDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

DateTime? parseGrowthDate(String text) {
  final value = text.trim();
  final numeric = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(value);
  if (numeric != null) {
    final day = int.parse(numeric.group(1)!);
    final month = int.parse(numeric.group(2)!);
    final year = int.parse(numeric.group(3)!);
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day ? date : null;
  }
  const months = ['januari', 'februari', 'maret', 'april', 'mei', 'juni',
    'juli', 'agustus', 'september', 'oktober', 'november', 'desember'];
  final parts = value.toLowerCase().split(RegExp(r'\s+'));
  if (parts.length == 3) {
    final day = int.tryParse(parts[0]);
    final month = months.indexOf(parts[1]) + 1;
    final year = int.tryParse(parts[2]);
    if (day != null && month > 0 && year != null) {
      final date = DateTime(year, month, day);
      if (date.year == year && date.month == month && date.day == day) return date;
    }
  }
  final iso = DateTime.tryParse(value);
  return iso == null ? null : DateUtils.dateOnly(iso);
}
