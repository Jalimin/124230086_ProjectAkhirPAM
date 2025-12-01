// Lokasi file: lib/screens/detail_pemupukan_page.dart

import 'package:flutter/material.dart';

class DetailPemupukanPage extends StatelessWidget {
  final String title;
  final String tanaman;

  const DetailPemupukanPage({
    super.key,
    required this.title,
    required this.tanaman,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tahapan', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Panduan pemberian pupuk untuk tanaman $tanaman.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // Tahap 1
            _buildTahapanItem(
              step: 1,
              waktu: '0 - 7 Hari Setelah Tanam (HST)',
              judul: 'Pemupukan Dasar',
              deskripsi: 'Berikan seluruh (100%) dosis SP-36/TSP dan sebagian (30%) dosis Urea & KCL. Taburkan merata di sekitar lubang tanam atau larikan.',
            ),
            
            // Tahap 2
            _buildTahapanItem(
              step: 2,
              waktu: '20 - 30 Hari Setelah Tanam (HST)',
              judul: 'Pemupukan Susulan I',
              deskripsi: 'Berikan sebagian (40%) dosis Urea & KCL. Pastikan tanah dalam kondisi lembab agar pupuk mudah larut dan diserap akar.',
            ),

            // Tahap 3
            _buildTahapanItem(
              step: 3,
              waktu: '40 - 50 Hari Setelah Tanam (HST)',
              judul: 'Pemupukan Susulan II',
              deskripsi: 'Berikan sisa (30%) dosis Urea & KCL. Ini penting untuk fase pembentukan buah/biji agar hasil panen maksimal.',
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Catatan: Lakukan pemupukan sebaiknya pada pagi atau sore hari. Hindari saat matahari terik atau hujan deras.',
                      style: TextStyle(color: Colors.blue[900], fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTahapanItem({required int step, required String waktu, required String judul, required String deskripsi}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lingkaran Nomor
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: Text(
              step.toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          // Teks Konten
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  waktu,
                  style: TextStyle(fontSize: 14, color: Colors.green[700], fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  deskripsi,
                  style: TextStyle(fontSize: 15, color: Colors.grey[800], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}