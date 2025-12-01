// Lokasi file: lib/screens/diagnosis_detail_page.dart
// (VERSI UPDATE: Menampilkan Jenis Penyakit 'diseaseType')

import 'package:flutter/material.dart';
import '../models/disease_model.dart';

class DiagnosisDetailPage extends StatelessWidget {
  final Disease disease;

  const DiagnosisDetailPage({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Penyakit"),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Gambar Besar
            SizedBox(
              width: double.infinity,
              height: 250,
              child: Image.network(
                disease.gambarPenyakitUrl ?? '',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                        SizedBox(height: 8),
                        Text("Gambar tidak tersedia"),
                      ],
                    ),
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),

            // 2. Konten Teks
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // --- TAMBAHAN: JENIS PENYAKIT (CHIP) ---
                  if (disease.diseaseType != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Text(
                        disease.diseaseType!, // Misal: "Jamur"
                        style: TextStyle(
                          fontSize: 14, 
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900
                        ),
                      ),
                    ),
                  // ---------------------------------------

                  // Nama Penyakit
                  Text(
                    disease.namaPenyakit,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Section Gejala
                  _buildSectionTitle(Icons.search, "Gejala & Tanda"),
                  const SizedBox(height: 8),
                  Text(
                    disease.gejala ?? 'Belum ada informasi gejala.',
                    style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                  ),
                  
                  const SizedBox(height: 32),

                  // Section Solusi
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[100]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(Icons.healing, "Solusi Penanganan", color: Colors.green[800]!),
                        const SizedBox(height: 12),
                        Text(
                          disease.solusiPenanganan ?? 'Belum ada informasi solusi.',
                          style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                        ),
                      ],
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

  Widget _buildSectionTitle(IconData icon, String title, {Color color = Colors.black}) {
    return Row(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}