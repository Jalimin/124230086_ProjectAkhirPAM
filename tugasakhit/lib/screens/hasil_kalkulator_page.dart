// Lokasi file: lib/screens/hasil_kalkulator_page.dart
// KODE FULL (Format Pintar: Gram untuk Kecil, KG untuk Besar)

import 'package:flutter/material.dart';
import 'rincian_pemupukan_page.dart'; 

class HasilKalkulatorPage extends StatelessWidget {
  final String tanaman;
  final double luasLahan;
  final String satuan;
  
  final double butuhN;
  final double butuhP;
  final double butuhK;

  const HasilKalkulatorPage({
    super.key,
    required this.tanaman,
    required this.luasLahan,
    required this.satuan,
    required this.butuhN,
    required this.butuhP,
    required this.butuhK,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Konversi Luas ke Hektar
    double luasHektar = luasLahan;
    if (satuan == 'Meter Persegi') {
      luasHektar = luasLahan / 10000.0; 
    } else if (satuan == 'Ekar') {
      luasHektar = luasLahan * 0.404686;
    }

    // 2. Hitung Total Kebutuhan (Kg)
    double totalN = butuhN * luasHektar;
    double totalP = butuhP * luasHektar;
    double totalK = butuhK * luasHektar;

    // 3. Konversi ke Pupuk Komersial
    double pupukUrea = totalN / 0.46;
    double pupukSP36 = totalP / 0.36;
    double pupukKCL = totalK / 0.60;

    // 4. Hitung Karung (50kg)
    int karungUrea = (pupukUrea / 50).ceil();
    int karungSP36 = (pupukSP36 / 50).ceil();
    int karungKCL = (pupukKCL / 50).ceil();

    // Hitung Rincian untuk dikirim ke halaman detail (kg)
    double dasarUrea = pupukUrea * 0.3;
    double dasarSP36 = pupukSP36 * 1.0; 
    double dasarKCL = pupukKCL * 0.5;

    double susulan1Urea = pupukUrea * 0.35;
    double susulan1SP36 = 0;
    double susulan1KCL = 0;

    double susulan2Urea = pupukUrea * 0.35;
    double susulan2SP36 = 0;
    double susulan2KCL = pupukKCL * 0.5;

    String luasTampil = luasLahan.toStringAsFixed(luasLahan.truncateToDouble() == luasLahan ? 0 : 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Pupuk', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(
                    "$luasTampil $satuan",
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  Text(
                    "Target Lahan: $tanaman",
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "Total Kebutuhan Musim Ini:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // KARTU TOTAL
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Kombinasi Pupuk Tunggal", 
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPupukItem("Urea (N)", pupukUrea, karungUrea)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildPupukItem("SP-36 (P)", pupukSP36, karungSP36)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildPupukItem("KCL (K)", pupukKCL, karungKCL)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RincianPemupukanPage(
                                dasarUrea: dasarUrea,
                                dasarSP36: dasarSP36,
                                dasarKCL: dasarKCL,
                                susulan1Urea: susulan1Urea,
                                susulan1SP36: susulan1SP36,
                                susulan1KCL: susulan1KCL,
                                susulan2Urea: susulan2Urea,
                                susulan2SP36: susulan2SP36,
                                susulan2KCL: susulan2KCL,
                              ),
                            ),
                          );
                        }, 
                        icon: const Icon(Icons.list_alt),
                        label: const Text("Lihat Tahapan Aplikasi"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[50],
                          foregroundColor: Colors.blue[800],
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET PINTAR: OTOMATIS GANTI KG / GRAM ---
  Widget _buildPupukItem(String nama, double beratKg, int karung) {
    
    String beratTampil;
    
    // LOGIKA KONVERSI:
    if (beratKg < 1.0 && beratKg > 0) {
      // Jika kurang dari 1 kg, ubah ke gram
      double beratGr = beratKg * 1000;
      beratTampil = "${beratGr.toStringAsFixed(0)} gr";
    } else {
      // Jika 1 kg atau lebih, tetap kg
      beratTampil = "${beratKg.toStringAsFixed(1)} kg";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            beratTampil, // Tampilkan hasil konversi
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ),
        Text(
          "± $karung Sak",
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}