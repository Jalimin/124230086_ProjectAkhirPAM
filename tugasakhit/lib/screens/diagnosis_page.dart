// Lokasi file: lib/screens/diagnosis_page.dart
// (VERSI UPDATE: Menampilkan Jenis Penyakit di List)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/disease_controller.dart';
import '../models/disease_model.dart';
import 'diagnosis_detail_page.dart';

class DiagnosisPage extends StatefulWidget {
  final String? autoSearchQuery;
  const DiagnosisPage({super.key, this.autoSearchQuery});

  @override
  State<DiagnosisPage> createState() => _DiagnosisPageState();
}

class _DiagnosisPageState extends State<DiagnosisPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    Future.microtask(() {
      final controller = context.read<DiseaseController>();
      controller.fetchAllDiseases().then((_) {
        if (widget.autoSearchQuery != null) {
          _searchController.text = widget.autoSearchQuery!;
          controller.filterDiseases(widget.autoSearchQuery!);
        }
      });
    });

    _searchController.addListener(() {
      context.read<DiseaseController>().filterDiseases(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Penyakit'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama penyakit atau gejala...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          Expanded(
            child: Consumer<DiseaseController>(
              builder: (context, controller, child) {
                if (controller.isLoading && controller.filteredDiseases.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (controller.errorMessage != null && controller.filteredDiseases.isEmpty) {
                  return Center(child: Text('Error: ${controller.errorMessage}'));
                }

                if (controller.filteredDiseases.isEmpty) {
                  return const Center(child: Text('Data penyakit tidak ditemukan.'));
                }

                return ListView.builder(
                  itemCount: controller.filteredDiseases.length,
                  itemBuilder: (context, index) {
                    final Disease disease = controller.filteredDiseases[index];
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Image.network(
                          disease.gambarPenyakitUrl ?? '',
                          width: 50, height: 50, fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.local_florist, size: 40, color: Colors.grey),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- TAMPILKAN JENIS (CHIP KECIL) ---
                            if (disease.diseaseType != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                margin: const EdgeInsets.only(bottom: 4),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  disease.diseaseType!,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange.shade900),
                                ),
                              ),
                            // ------------------------------------
                            Text(disease.namaPenyakit, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        subtitle: Text(
                          disease.gejala ?? '',
                          maxLines: 1,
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
          ),
        ],
      ),
    );
  }
}