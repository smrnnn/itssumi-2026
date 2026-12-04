import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../toddler/update_growth_screen.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart';
import '../../widgets/growth_assessment_notice.dart';

class ProfilScreen extends StatelessWidget {
  final bool hasData;
  final ChildProfile? childData;
  final Function(int) onSwitchTab;
  final VoidCallback onAddData;
  final VoidCallback onDataUpdated;

  const ProfilScreen({
    Key? key,
    required this.hasData,
    this.childData,
    required this.onSwitchTab,
    required this.onAddData,
    required this.onDataUpdated,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!hasData) return const Center(child: Text("Tampilan Kosong Profil"));

    final akg = CalculationHelper.calculateAKG(childData?.birthDate ?? '');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- KARTU IDENTITAS ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))]),
            child: Column(
              children: [
                Row(
                  children: [
                    Stack(
                      children: [
                        const CircleAvatar(radius: 36, backgroundColor: AppTheme.surfaceContainerHigh, child: Icon(Icons.face, size: 36, color: AppTheme.outline)),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Color(0xFF02677F), shape: BoxShape.circle),
                            child: const Icon(Icons.male, color: Colors.white, size: 12),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(childData?.name ?? 'Nama Balita', style: AppTheme.headlineMd.copyWith(fontSize: 18)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                child: Text("Aktif", style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontSize: 10)),
                              )
                            ],
                          ),
                          Text("${childData?.gender ?? '-'} • Lahir ${childData?.birthDate ?? '-'}", style: AppTheme.bodySm),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.local_hospital, color: AppTheme.primary, size: 14),
                              const SizedBox(width: 4),
                              Text("Lokasi pemeriksaan belum dicatat", style: AppTheme.labelMd.copyWith(fontSize: 11)),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerLeft, child: Text("Alergi Makanan Terdeteksi:", style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold))),
                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (childData!.allergies.isEmpty)
                        ? [Text("Tidak ada alergi", style: AppTheme.bodySm)]
                        : childData!.allergies.map((allergy) {
                      return _buildAllergyChip(allergy, Icons.warning_amber_rounded);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          GrowthAssessmentNotice(child: childData),
          const SizedBox(height: 12),
          // --- STATUS GIZI TERAKHIR ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Status Gizi Terakhir", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
                        Text("Menunggu perhitungan Z-score", style: AppTheme.bodySm),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.primaryFixed.withOpacity(0.4), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_note, color: AppTheme.primary, size: 12),
                          const SizedBox(width: 4),
                          Text(childData?.lastUpdated ?? "-", style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontSize: 10)),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(child: _buildStatMini("Berat Badan", "${childData?.weight ?? '-'} kg", Icons.scale)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStatMini("Tinggi Badan", "${childData?.height ?? '-'} cm", Icons.straighten)),
                  ],
                ),

                const SizedBox(height: 12),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.8,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  children: [
                    _buildStatusGiziCard("BB/U", "Belum dinilai", "Berat menurut Usia", "-"),
                    _buildStatusGiziCard("TB/U", "Belum dinilai", "Tinggi menurut Usia", "-"),
                    _buildStatusGiziCard("BB/TB", "Belum dinilai", "Proporsi Badan", "-"),
                    _buildStatusGiziCard("IMT/U", "Belum dinilai", "Indeks Massa Tubuh", "-"),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop, color: AppTheme.primary, size: 14),
                      const SizedBox(width: 6),
                      Expanded(child: Text("Pengukuran diinput pengguna; belum diverifikasi petugas", style: AppTheme.labelMd.copyWith(fontSize: 10))),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- KEBUTUHAN GIZI HARIAN (AKG DINAMIS) ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Kebutuhan Gizi Harian (AKG)", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
                        Text("Target nutrisi balita usia ${CalculationHelper.calculateAge(childData!.birthDate)}", style: AppTheme.bodySm),
                      ],
                    ),
                    const Icon(Icons.restaurant, color: AppTheme.primary),
                  ],
                ),
                const SizedBox(height: 16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  childAspectRatio: 1.4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  children: [
                    _buildAkgCard("Energi", akg['energi']!, "kkal"),
                    _buildAkgCard("Protein", akg['protein']!, "gram"),
                    _buildAkgCard("Lemak", akg['lemak']!, "gram"),
                    _buildAkgCard("Karbo", akg['karbo']!, "gram"),
                    _buildAkgCard("Serat", akg['serat']!, "gram"),
                    _buildAkgCard("Cairan", akg['air']!, "ml"),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- AKSI & FITUR CEPAT ---
          Text("Aksi & Fitur Cepat", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
          const SizedBox(height: 12),

          InkWell(
            onTap: () async {
              final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UpdateGrowthScreen())
              );
              if (result == true) {
                onDataUpdated();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.add, color: Colors.white)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Input Data Tumbuh Kembang", style: AppTheme.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text("Catat hasil timbang atau ukur TB baru", style: AppTheme.bodySm.copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: () => onSwitchTab(1),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5))),
              child: Row(
                children: [
                  const CircleAvatar(backgroundColor: AppTheme.primaryFixed, child: Icon(Icons.soup_kitchen, color: AppTheme.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Rekomendasi Menu Khusus ${childData?.name ?? 'Balita'}", style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                        Text("Otomatis bebas olahan alergen", style: AppTheme.bodySm),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.outline),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAllergyChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: AppTheme.errorContainer.withOpacity(0.6), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.error.withOpacity(0.2))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.onErrorContainer),
          const SizedBox(width: 6),
          Text(label, style: AppTheme.labelMd.copyWith(color: AppTheme.onErrorContainer, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatMini(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary, size: 16),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.labelMd.copyWith(fontSize: 10)),
              Text(value, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusGiziCard(String title, String status, String desc, String zScore) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(status, style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          Text(desc, style: AppTheme.bodySm.copyWith(fontSize: 9)),
          const Divider(height: 10, thickness: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Z-Score", style: AppTheme.labelMd.copyWith(fontSize: 9)),
              Text(zScore, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAkgCard(String label, String value, String unit) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppTheme.labelMd.copyWith(fontSize: 10)),
          Text(value, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
          Text(unit, style: AppTheme.bodySm.copyWith(fontSize: 9)),
        ],
      ),
    );
  }
}