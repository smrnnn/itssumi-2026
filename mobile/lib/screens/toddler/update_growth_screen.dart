import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/child_service.dart';
import '../../models/child_profile.dart';
import '../../utils/calculation_helper.dart'; // Import untuk hitung umur

class UpdateGrowthScreen extends StatefulWidget {
  const UpdateGrowthScreen({Key? key}) : super(key: key);

  @override
  State<UpdateGrowthScreen> createState() => _UpdateGrowthScreenState();
}

class _UpdateGrowthScreenState extends State<UpdateGrowthScreen> {
  final _dateController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _lkController = TextEditingController();
  final _lilaController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedFacility;
  final List<String> _selectedConditions = [];
  bool _isAdditionalOpen = false;

  // Variabel untuk menyimpan data anak yang lama
  ChildProfile? _existingProfile;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  // Memuat data dari database lokal (SharedPreferences)
  void _loadExistingData() async {
    ChildProfile? profile = await ChildService().getChildData();
    if (!mounted) return;
    if (profile != null) {
      setState(() {
        _existingProfile = profile;
        // Isi otomatis form BB & TB dengan data terakhir
        _weightController.text = profile.weight;
        _heightController.text = profile.height;
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _lkController.dispose();
    _lilaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Catat Tumbuh Kembang", style: AppTheme.headlineMd.copyWith(fontSize: 16)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SUB HEADER ---
            Text("Catat Tumbuh Kembang", style: AppTheme.headlineLgMobile),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text("Pemeriksaan Rutin Posyandu & Klinik", style: AppTheme.bodySm),
              ],
            ),
            const SizedBox(height: 16),

            // --- PROFIL RINGKAS (DINAMIS) ---
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.3))),
              child: Row(
                children: [
                  const CircleAvatar(radius: 24, backgroundColor: AppTheme.primaryFixed, child: Icon(Icons.face, color: AppTheme.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // NAMA ANAK DINAMIS
                            Text(_existingProfile?.name ?? 'Memuat...', style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFFB7EAFF), borderRadius: BorderRadius.circular(4)),
                              child: Text(_existingProfile?.gender ?? '-', style: AppTheme.labelMd.copyWith(fontSize: 9)),
                            )
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.cake, size: 12, color: AppTheme.primary),
                            const SizedBox(width: 4),
                            // UMUR DINAMIS
                            Text(
                                _existingProfile != null ? CalculationHelper.calculateAge(_existingProfile!.birthDate) : '-',
                                style: AppTheme.bodySm.copyWith(fontSize: 10)
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.history, size: 12, color: Color(0xFF6B5E11)),
                            const SizedBox(width: 4),
                            Text("Terakhir: Hari ini", style: AppTheme.bodySm.copyWith(fontSize: 10)),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- SEKSI 1: JADWAL & LOKASI ---
            _buildSectionTitle(Icons.event_note, "Jadwal & Lokasi Pengukuran", "Waktu dan fasilitas pencatatan data", AppTheme.primaryFixed),
            const SizedBox(height: 12),

            _buildRequiredLabel("Tanggal Pemeriksaan"),
            const SizedBox(height: 8),
            TextField(
              controller: _dateController,
              readOnly: true,
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppTheme.primary,
                          onPrimary: Colors.white,
                          onSurface: AppTheme.onSurface,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );

                if (pickedDate != null) {
                  final List<String> bulan = [
                    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
                    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
                  ];
                  String formattedDate = "${pickedDate.day} ${bulan[pickedDate.month - 1]} ${pickedDate.year}";

                  setState(() {
                    _dateController.text = formattedDate;
                  });
                }
              },
              decoration: InputDecoration(
                hintText: "Pilih Tanggal Pemeriksaan...",
                hintStyle: AppTheme.bodySm.copyWith(color: AppTheme.outline),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.calendar_month, color: AppTheme.primary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.outlineVariant)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.outlineVariant)),
              ),
            ),
            const SizedBox(height: 16),

            _buildRequiredLabel("Tempat Pengukuran / Fasilitas"),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3.5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: [
                _buildFacilityButton("Posyandu Melati", Icons.domain),
                _buildFacilityButton("Puskesmas", Icons.local_hospital),
                _buildFacilityButton("Rumah", Icons.home),
                _buildFacilityButton("Dokter Anak", Icons.medical_services),
              ],
            ),
            const SizedBox(height: 24),

            // --- SEKSI 2: ANTROPOMETRI ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildSectionTitle(Icons.straighten, "Antropometri Balita *", "Hasil pengukuran fisik akurat", const Color(0xFFB7EAFF)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
                  child: Text("Terbaru", style: AppTheme.labelMd.copyWith(fontSize: 10)),
                )
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildMeasurementCard("Berat Badan", "KG", _weightController, "kg", true)),
                const SizedBox(width: 12),
                Expanded(child: _buildMeasurementCard("Tinggi Badan", "CM", _heightController, "cm", false)),
              ],
            ),
            const SizedBox(height: 12),

            // Accordion Pengukuran Tambahan
            Container(
              decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5))),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => setState(() => _isAdditionalOpen = !_isAdditionalOpen),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.tune, color: AppTheme.primary, size: 20),
                              const SizedBox(width: 8),
                              Text("Pengukuran Tambahan (LK & LiLA)", style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Icon(_isAdditionalOpen ? Icons.expand_less : Icons.expand_more, color: AppTheme.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                  if (_isAdditionalOpen)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                      child: Row(
                        children: [
                          Expanded(child: _buildSmallInput("Lingkar Kepala", "LK *", _lkController, "cm")),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSmallInput("Lingkar Lengan", "LiLA *", _lilaController, "cm")),
                        ],
                      ),
                    )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- SEKSI 3: KONDISI & CATATAN ---
            _buildSectionTitle(Icons.sentiment_satisfied, "Kondisi & Catatan Khusus", "Konteks saat penimbangan dilakukan", AppTheme.tertiaryFixed),
            const SizedBox(height: 12),
            Text("Kondisi Si Kecil Saat Ini (Opsional)", style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: ["Sehat Ceria", "Sedang Batuk/Flu", "Nafsu Makan Turun", "Tumbuh Gigi"].map((cond) {
                bool isSelected = _selectedConditions.contains(cond);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) { _selectedConditions.remove(cond); } else { _selectedConditions.add(cond); }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.outlineVariant),
                    ),
                    child: Text(cond, style: AppTheme.labelMd.copyWith(color: isSelected ? Colors.white : AppTheme.onSurface)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Catatan tambahan (Opsional). Misal: Makan lahap tanpa GTM...",
                hintStyle: AppTheme.bodySm.copyWith(color: AppTheme.outline),
                filled: true, fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.outlineVariant)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.outlineVariant)),
              ),
            ),
            const SizedBox(height: 100), // Spasi untuk bottom bar
          ],
        ),
      ),

      // --- BOTTOM BAR (LOGIKA SIMPAN) ---
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    side: BorderSide(color: AppTheme.outlineVariant),
                  ),
                  child: Text("Batal", style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold, color: AppTheme.onSurface)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_dateController.text.isEmpty || _weightController.text.isEmpty || _heightController.text.isEmpty || _selectedFacility == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mohon lengkapi data wajib (bertanda *)'), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    ChildProfile? oldProfile = await ChildService().getChildData();

                    if (oldProfile != null) {
                      // Dapatkan tanggal dari inputan form
                      String inputDate = _dateController.text;

                      // Buat riwayat baru
                      final weight = double.tryParse(_weightController.text.replaceAll(',', '.'));
                      final height = double.tryParse(_heightController.text.replaceAll(',', '.'));
                      if (weight == null || height == null || weight <= 0 || height <= 0) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Berat dan tinggi badan harus berupa angka positif.')),
                        );
                        return;
                      }
                      GrowthRecord newRecord = GrowthRecord(
                        date: inputDate,
                        weight: weight,
                        height: height,
                        note: _notesController.text.trim(),
                        conditions: List<String>.from(_selectedConditions),
                        facility: _selectedFacility ?? '',
                      );

                      // Gabungkan riwayat lama dengan yang baru
                      List<GrowthRecord> newHistory = List.from(oldProfile.history);
                      newHistory.add(newRecord);

                      // Buat profil baru
                      ChildProfile updatedProfile = ChildProfile(
                        name: oldProfile.name,
                        birthDate: oldProfile.birthDate,
                        gender: oldProfile.gender,
                        weight: weight.toString(),
                        height: height.toString(),
                        allergies: oldProfile.allergies,
                        lastUpdated: inputDate, // Update tanggal
                        history: newHistory, // Simpan riwayat baru
                      );

                      await ChildService().saveChildData(updatedProfile);
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data Tumbuh Kembang Tersimpan!')));
                      Navigator.pop(context, true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Simpan Catatan", style: AppTheme.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BANTUAN ---

  Widget _buildRequiredLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
        children: const [
          TextSpan(text: " *", style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title, String subtitle, Color iconBg) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: AppTheme.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold)),
              Text(subtitle, style: AppTheme.bodySm.copyWith(fontSize: 10)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildFacilityButton(String label, IconData icon) {
    bool isSelected = _selectedFacility == label;
    return InkWell(
      onTap: () => setState(() => _selectedFacility = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppTheme.primary : AppTheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTheme.labelMd.copyWith(color: isSelected ? Colors.white : AppTheme.onSurface, fontSize: 11),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementCard(String title, String unitBadge, TextEditingController controller, String unitText, bool isWeight) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: title,
                  style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                  children: const [TextSpan(text: " *", style: TextStyle(color: Colors.red))],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isWeight ? AppTheme.primaryFixed : const Color(0xFFB7EAFF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(unitBadge, style: AppTheme.labelMd.copyWith(fontSize: 9, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: AppTheme.headlineLgMobile.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                      hintText: "0.0",
                      hintStyle: AppTheme.headlineLgMobile.copyWith(fontSize: 24, color: AppTheme.outlineVariant),
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero
                  ),
                ),
              ),
              Text(unitText, style: AppTheme.labelLg.copyWith(color: AppTheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isWeight ? Icons.trending_up : Icons.accessibility_new, size: 12, color: isWeight ? AppTheme.primary : AppTheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  "Wajib diisi",
                  style: AppTheme.labelMd.copyWith(fontSize: 9, color: AppTheme.outline),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmallInput(String title, String badge, TextEditingController controller, String unit) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.outlineVariant)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTheme.labelMd.copyWith(fontSize: 10)),
              Text(badge, style: AppTheme.labelMd.copyWith(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: AppTheme.labelLg.copyWith(fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                      hintText: "0.0",
                      isDense: true,
                      border: InputBorder.none
                  ),
                ),
              ),
              Text(unit, style: AppTheme.bodySm),
            ],
          )
        ],
      ),
    );
  }
}