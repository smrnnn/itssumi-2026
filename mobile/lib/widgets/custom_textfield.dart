import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTheme.labelLg),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          keyboardType: widget.isPassword
              ? TextInputType.visiblePassword
              : widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.isPassword && _obscureText,
          autocorrect: !widget.isPassword,
          enableSuggestions: !widget.isPassword,
          style: AppTheme.bodyMd,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: AppTheme.bodyMd.copyWith(
              color: AppTheme.onSurfaceVariant,
            ),
            prefixIcon: Icon(widget.prefixIcon, color: AppTheme.outline),
            suffixIcon: widget.isPassword
                ? IconButton(
              tooltip: _obscureText
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              icon: Icon(
                _obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppTheme.outline,
              ),
              onPressed: widget.enabled
                  ? () => setState(() => _obscureText = !_obscureText)
                  : null,
            )
                : null,
            errorMaxLines: 3,
            filled: true,
            fillColor: AppTheme.surfaceContainerLowest,
          ),
        ),
      ],
    );
  }
}
