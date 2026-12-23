import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/menu_api_service.dart';

class MenuPhoto extends StatefulWidget {
  const MenuPhoto({
    super.key,
    required this.menuId,
    required this.photoPath,
    required this.api,
    this.height = 140,
  });

  final int menuId;
  final String? photoPath;
  final MenuApiService? api;
  final double height;

  @override
  State<MenuPhoto> createState() => _MenuPhotoState();
}

class _MenuPhotoState extends State<MenuPhoto> {
  Future<Uint8List?>? _photo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant MenuPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.menuId != widget.menuId ||
        oldWidget.photoPath != widget.photoPath ||
        oldWidget.api != widget.api) {
      _load();
    }
  }

  void _load() {
    final api = widget.api;
    final path = widget.photoPath;
    _photo = api != null && path != null && path.trim().isNotEmpty
        ? api.getPhoto(widget.menuId)
        : null;
  }

  Widget _placeholder() => Container(
    width: double.infinity,
    height: widget.height,
    decoration: BoxDecoration(
      color: AppTheme.primaryFixed,
      borderRadius: BorderRadius.circular(14),
    ),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.restaurant_menu_rounded,
          size: 38,
          color: AppTheme.primary,
        ),
        const SizedBox(height: 8),
        Text('Foto belum tersedia', style: AppTheme.bodySm),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    if (photo == null) return _placeholder();

    return FutureBuilder<Uint8List?>(
      // Reset snapshot ketika foto atau akun berubah.
      key: ObjectKey(photo),
      future: photo,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              color: AppTheme.primaryFixed,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2),
          );
        }
        final bytes = snapshot.data;
        if (snapshot.hasError || bytes == null) return _placeholder();
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.memory(
            bytes,
            width: double.infinity,
            height: widget.height,
            fit: BoxFit.cover,
            cacheWidth: 800,
            semanticLabel: 'Foto makanan',
            errorBuilder: (_, _, _) => _placeholder(),
          ),
        );
      },
    );
  }
}
