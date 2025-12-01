// Lokasi file: lib/screens/rincian_pemupukan_page.dart
// KODE FULL (Format Cerdas: Gram vs KG di Rincian)

import 'package:flutter/material.dart';

class RincianPemupukanPage extends StatelessWidget {
  // Kita terima data angka yang sudah dihitung (dalam satuan KG)
  final double dasarUrea, dasarSP36, dasarKCL;
  final double susulan1Urea, susulan1SP36, susulan1KCL;
  final double susulan2Urea, susulan2SP36, susulan2KCL;

  const RincianPemupukanPage({
    super.key,
    required this.dasarUrea, required this.dasarSP36, required this.dasarKCL,
    required this.susulan1Urea, required this.susulan1SP36, required this.susulan1KCL,
    required this.susulan2Urea, required this.susulan2SP36, required this.susulan2KCL,
  });

  // --- FUNGSI HELPER FORMAT BERAT ---
  String _formatBerat(double beratKg) {
    if (beratKg < 1.0 && beratKg > 0) {
      // Jika kurang dari 1 kg, konversi ke gram (bulatkan)
      return "${(beratKg * 1000).toStringAsFixed(0)} gr";
    } else {
      // Jika 1 kg atau lebih, tetap kg (1 angka desimal)
      return "${beratKg.toStringAsFixed(1)} kg";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tahapan Aplikasi Pupuk", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Jadwal & Dosis:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Ikuti panduan waktu dan takaran berikut agar pemupukan efektif.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),

            // --- LIST TAHAPAN (Timeline) ---
            
            // 1. Pupuk Dasar
            _buildScheduleItem(
              step: 1,
              title: "Pemupukan Dasar",
              time: "0 - 7 Hari Setelah Tanam",
              color: Colors.green,
              urea: dasarUrea,
              sp36: dasarSP36,
              kcl: dasarKCL,
              desc: "Campurkan dengan tanah atau tugal di samping lubang tanam sebelum/saat tanam.",
            ),

            // 2. Susulan I
            _buildScheduleItem(
              step: 2,
              title: "Susulan I (Vegetatif)",
              time: "20 - 25 Hari Setelah Tanam",
              color: Colors.orange,
              urea: susulan1Urea,
              sp36: susulan1SP36,
              kcl: susulan1KCL,
              desc: "Fokus pertumbuhan daun dan akar. Lakukan setelah penyiangan gulma.",
            ),

            // 3. Susulan II
            _buildScheduleItem(
              step: 3,
              title: "Susulan II (Generatif)",
              time: "40 - 45 Hari Setelah Tanam",
              color: Colors.purple,
              urea: susulan2Urea,
              sp36: susulan2SP36,
              kcl: susulan2KCL,
              desc: "Penting untuk pembentukan bunga dan buah/umbi agar maksimal.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem({
    required int step,
    required String title,
    required String time,
    required Color color,
    required double urea,
    required double sp36,
    required double kcl,
    required String desc,
  }) {
    // Filter pupuk yang ada isinya (> 0)
    // Dan gunakan format pintar (gr/kg)
    List<String> dosageList = [];
    
    if (urea > 0.001) dosageList.add("Urea: ${_formatBerat(urea)}");
    if (sp36 > 0.001) dosageList.add("SP-36: ${_formatBerat(sp36)}");
    if (kcl > 0.001) dosageList.add("KCL: ${_formatBerat(kcl)}");

    // Jika tahap ini tidak ada pupuk sama sekali, sembunyikan
    if (dosageList.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lingkaran Nomor
          Column(
            children: [
              Container(
                width: 32, height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text("$step", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              Container(width: 2, height: 100, color: Colors.grey.shade200),
            ],
          ),
          const SizedBox(width: 16),
          
          // Isi Konten
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
                Text(time, style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                
                // Kotak Dosis
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: dosageList.map((text) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 8, color: Colors.black54),
                          const SizedBox(width: 8),
                          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(desc, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}