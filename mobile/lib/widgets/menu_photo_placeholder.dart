import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// foto_path masih berupa path penyimpanan Laravel, bukan URL API publik.
/// Tidak menggunakan gambar demo karena dapat menggambarkan resep berbeda.
class MenuPhotoPlaceholder extends StatelessWidget {
  const MenuPhotoPlaceholder({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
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
          Text('Foto belum terhubung', style: AppTheme.bodySm),
        ],
      ),
    );
  }
}
