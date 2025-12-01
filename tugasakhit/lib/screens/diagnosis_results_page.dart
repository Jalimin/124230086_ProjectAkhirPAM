// Lokasi file: lib/screens/diagnosis_results_page.dart
// (VERSI UPDATE: Menampilkan Jenis Penyakit)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/disease_controller.dart';
import '../models/disease_model.dart';
import 'diagnosis_detail_page.dart'; 

class DiagnosisResultsPage extends StatelessWidget {
  const DiagnosisResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Diagnosis'),
      ),
      body: Consumer<DiseaseController>(
        builder: (context, controller, child) {
          
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null) {
            return Center(child: Text('Error: ${controller.errorMessage}'));
          }

          if (controller.diagnosisResults.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Tidak ditemukan penyakit yang cocok dengan kombinasi gejala tersebut.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }

          // SUKSES: Tampilkan hasil yang cocok
          return ListView.builder(
            itemCount: controller.diagnosisResults.length,
            itemBuilder: (context, index) {
              final Disease disease = controller.diagnosisResults[index];
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Image.network(
                    disease.gambarPenyakitUrl ?? '',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.local_florist, size: 40);
                    },
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- TAMPILKAN JENIS PENYAKIT ---
                      if (disease.diseaseType != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            disease.diseaseType!, // Misal: "Jamur"
                            style: TextStyle(
                              fontSize: 10, 
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade900
                            ),
                          ),
                        ),
                      // --------------------------------
                      
                      Text(disease.namaPenyakit),
                    ],
                  ),
                  subtitle: Text(
                    disease.gejala ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => DiagnosisDetailPage(disease: disease),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}