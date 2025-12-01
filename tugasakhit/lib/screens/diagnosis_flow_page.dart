// Lokasi file: lib/screens/diagnosis_flow_page.dart
// KODE FULL (FIX: Tombol Back HP berfungsi di Langkah 2)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/disease_controller.dart';
import 'diagnosis_results_page.dart';

class DiagnosisFlowPage extends StatefulWidget {
  const DiagnosisFlowPage({super.key});

  @override
  State<DiagnosisFlowPage> createState() => _DiagnosisFlowPageState();
}

class _DiagnosisFlowPageState extends State<DiagnosisFlowPage> {
  // Variabel untuk menyimpan pilihan user
  // null = Langkah 1
  // terisi = Langkah 2
  String? _selectedPart; 
  
  bool _isLoading = false;

  // --- DATA VISUAL ---
  final Map<String, List<Map<String, dynamic>>> _symptomData = {
    'Daun': [
      {'label': 'Bercak / Bintik', 'tag': 'bercak_daun', 'icon': Icons.lens_blur, 'color': Colors.brown},
      {'label': 'Menguning (Klorosis)', 'tag': 'daun_kuning', 'icon': Icons.wb_sunny, 'color': Colors.orange},
      {'label': 'Keriting / Keriput', 'tag': 'daun_keriting', 'icon': Icons.waves, 'color': Colors.green},
      {'label': 'Berlubang / Dimakan', 'tag': 'daun_berlubang', 'icon': Icons.incomplete_circle, 'color': Colors.teal},
      {'label': 'Ada Serbuk Putih', 'tag': 'putih_tepung', 'icon': Icons.cloud, 'color': Colors.grey},
      {'label': 'Layu / Menggulung', 'tag': 'daun_layu', 'icon': Icons.arrow_downward, 'color': Colors.lime},
    ],
    'Batang & Akar': [
      {'label': 'Batang Busuk / Lendir', 'tag': 'batang_busuk', 'icon': Icons.view_week, 'color': Colors.brown},
      {'label': 'Akar Busuk / Bengkak', 'tag': 'akar_busuk', 'icon': Icons.grass, 'color': Colors.black54},
      {'label': 'Tanaman Layu Mendadak', 'tag': 'layu_mendadak', 'icon': Icons.warning, 'color': Colors.red},
    ],
    'Buah / Umbi': [ 
      {'label': 'Busuk / Berair', 'tag': 'buah_busuk', 'icon': Icons.circle, 'color': Colors.brown},
      {'label': 'Bercak / Koreng', 'tag': 'bercak_buah', 'icon': Icons.lens, 'color': Colors.deepOrange},
    ],
    'Hama & Serangga': [
      {'label': 'Hama Terlihat (Ulat/Kutu)', 'tag': 'hama_serangga', 'icon': Icons.pest_control, 'color': Colors.red},
    ],
  };

  Future<void> _onSymptomSelected(String tag) async {
    setState(() => _isLoading = true);
    await context.read<DiseaseController>().findDiagnosis([tag]);
    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const DiagnosisResultsPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // --- FITUR UTAMA: POPSCOPE ---
    // Ini untuk mengatur tombol Back HP
    return PopScope(
      // canPop: true jika di Langkah 1 (Boleh keluar)
      // canPop: false jika di Langkah 2 (Tahan dulu, jangan keluar)
      canPop: _selectedPart == null,
      
      onPopInvoked: (didPop) {
        if (didPop) return; // Jika sudah keluar, biarkan

        // Jika ditahan (artinya sedang di Langkah 2), kembalikan ke Langkah 1
        if (_selectedPart != null) {
          setState(() {
            _selectedPart = null;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_selectedPart == null ? 'Langkah 1: Pilih Bagian' : 'Langkah 2: Pilih Gejala'),
          leading: _selectedPart != null 
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _selectedPart = null), // Tombol Back di AppBar
              )
            : null, 
        ),
        body: _selectedPart == null 
            ? _buildPartSelector() 
            : _buildSymptomSelector(),
      ),
    );
  }

  // --- TAMPILAN 1: PILIH BAGIAN TANAMAN ---
  Widget _buildPartSelector() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          "Di bagian mana masalah terlihat?",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        
        _buildPartCard('Daun', Icons.eco, Colors.green),
        _buildPartCard('Batang & Akar', Icons.park, Colors.brown),
        _buildPartCard('Hama & Serangga', Icons.bug_report, Colors.red),
        _buildPartCard('Buah / Umbi', Icons.apple, Colors.orange), 
      ],
    );
  }

  Widget _buildPartCard(String title, IconData icon, Color color) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() {
            _selectedPart = title;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 20),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // --- TAMPILAN 2: PILIH GEJALA VISUAL ---
  Widget _buildSymptomSelector() {
    final symptoms = _symptomData[_selectedPart] ?? [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            "Apa masalah pada $_selectedPart?",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, 
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1, 
            ),
            itemCount: symptoms.length,
            itemBuilder: (context, index) {
              final item = symptoms[index];
              return _buildVisualSymptomCard(
                item['label'],
                item['tag'],
                item['icon'],
                item['color'],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVisualSymptomCard(String label, String tag, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _onSymptomSelected(tag),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: color), 
            const SizedBox(height: 16),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}