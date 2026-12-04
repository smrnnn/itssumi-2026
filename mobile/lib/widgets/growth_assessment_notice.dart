import 'package:flutter/material.dart';
import '../models/child_profile.dart';

/// Kartu ringkas: tidak menebak kategori gizi sebelum Z-score valid.
class GrowthAssessmentNotice extends StatelessWidget {
  final ChildProfile? child;
  const GrowthAssessmentNotice({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse((child?.weight ?? '').replaceAll(',', '.'));
    final height = double.tryParse((child?.height ?? '').replaceAll(',', '.'));
    final valid = weight != null && weight > 0 && height != null && height > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF2D9A9)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.info_outline_rounded, color: Color(0xFF906416), size: 21),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Status gizi: Belum dinilai',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF6D511B))),
          const SizedBox(height: 3),
          Text(valid
              ? 'Status BB/U, TB/U, BB/TB, dan IMT/U menunggu perhitungan Z-score resmi. Jika pertumbuhan anak dikhawatirkan, konsultasikan ke Posyandu atau Puskesmas.'
              : 'Lengkapi data anak untuk penilaian pertumbuhan.',
              style: const TextStyle(fontSize: 12.5, height: 1.35, color: Color(0xFF66502A))),
        ])),
      ]),
    );
  }
}
