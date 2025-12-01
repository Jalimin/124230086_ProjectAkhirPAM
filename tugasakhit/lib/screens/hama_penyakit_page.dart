// Lokasi file: lib/screens/hama_penyakit_page.dart
// KODE FULL (Update Daftar Tanaman Lengkap)

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'diagnosis_detail_page.dart'; 
import '../models/disease_model.dart'; 

final supabase = Supabase.instance.client;

class HamaPenyakitPage extends StatefulWidget {
  const HamaPenyakitPage({super.key});

  @override
  State<HamaPenyakitPage> createState() => _HamaPenyakitPageState();
}

class _HamaPenyakitPageState extends State<HamaPenyakitPage> {
  String _selectedTanaman = 'Pisang'; 
  
  // --- DAFTAR TANAMAN (SUDAH URUT ABJAD A-Z) ---
  // (Termasuk Pisang)
 final List<String> _tanamanList = [
    'Bawang Merah', 
    'Bayam', 
    'Buncis', 
    'Cabai', 
    'Jagung', 
    'Jahe', 
    'Kacang Panjang', 
    'Kacang Tanah', 
    'Kangkung', 
    'Kedelai', 
    'Kentang', 
    'Kunyit', 
    'Labu Siam', 
    'Melon', 
    'Mentimun', 
    'Padi', 
    'Pare', 
    'Pepaya', 
    'Pisang', 
    'Sawi', 
    'Semangka', 
    'Singkong', 
    'Terong', 
    'Tomat', 
    'Ubi Jalar'
  ];
  // -------------------------------------
  
  List<Disease> _allDiseases = [];
  bool _isLoading = true;
  Map<int, Map<String, dynamic>> _extraData = {}; 

  @override
  void initState() {
    super.initState();
    _fetchDiseases();
  }

  Future<void> _fetchDiseases() async {
    setState(() {
      _isLoading = true;
      _allDiseases = [];
    });

    try {
      final data = await supabase
          .from('diseases')
          .select()
          .eq('plant_name', _selectedTanaman); 

      final List<Disease> loaded = (data as List).map((item) {
        return Disease(
          id: item['id'],
          namaPenyakit: item['nama_penyakit'],
          gejala: item['gejala'],
          solusiPenanganan: item['solusi_penanganan'],
          gambarPenyakitUrl: item['gambar_penyakit_url'],
        );
      }).toList();

      _extraData = {for (var item in data) item['id']: item};

      setState(() {
        _allDiseases = loaded;
        _isLoading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hama & Penyakit', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // HEADER PILIH TANAMAN
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Tanaman:", style: TextStyle(color: Colors.grey, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTanaman,
                      icon: const Icon(Icons.keyboard_arrow_down),
                      items: _tanamanList.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Row(
                            children: [
                              Icon(Icons.eco, color: Colors.green[700], size: 18),
                              const SizedBox(width: 8),
                              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedTanaman = val!);
                        _fetchDiseases(); 
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),

          // KONTEN
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _allDiseases.isEmpty
                    ? _buildEmptyState()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                              child: Text(
                                "Penyakit Berdasarkan Tahapan",
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                            
                            _buildStageSection("Tahap Pembibitan"),
                            _buildStageSection("Tahap Vegetatif"),
                            _buildStageSection("Tahap Berbuah"),
                            _buildStageSection("Tahap Panen"),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "Belum ada data untuk $_selectedTanaman",
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Silakan pilih tanaman lain.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildStageSection(String stageName) {
    final diseasesInStage = _allDiseases.where((d) {
      final rawData = _extraData[d.id];
      final dbStage = rawData?['growth_stage'] ?? '';
      return stageName.toLowerCase().contains(dbStage.toLowerCase()) && dbStage.isNotEmpty;
    }).toList();

    if (diseasesInStage.isEmpty) return const SizedBox.shrink(); 

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.green[100],
                child: Icon(Icons.eco, size: 16, color: Colors.green[800]),
              ),
              const SizedBox(width: 8),
              Text(stageName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: diseasesInStage.length,
            itemBuilder: (context, index) {
              final disease = diseasesInStage[index];
              final rawData = _extraData[disease.id];
              final type = rawData?['disease_type'] ?? 'Penyakit';

              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DiagnosisDetailPage(disease: disease)),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Image.network(
                          disease.gambarPenyakitUrl ?? '',
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            height: 120, 
                            color: Colors.grey[200], 
                            child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey)),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(type, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            const SizedBox(height: 4),
                            Text(
                              disease.namaPenyakit,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}