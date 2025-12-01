// Lokasi file: lib/screens/kalkulator_pupuk_page.dart
// KODE FULL (Tampilan per Meter Persegi dalam Gram)

import 'package:flutter/material.dart';
import 'hasil_kalkulator_page.dart'; 

class KalkulatorPupukPage extends StatefulWidget {
  const KalkulatorPupukPage({super.key});

  @override
  State<KalkulatorPupukPage> createState() => _KalkulatorPupukPageState();
}

class _KalkulatorPupukPageState extends State<KalkulatorPupukPage> {
  String _selectedTanaman = 'Padi';
  final TextEditingController _luasController = TextEditingController();
  
  // 1 = Hektar, 2 = Meter Persegi
  int _satuanValue = 2; // Default ke Meter Persegi biar cocok dengan konsep baru

  // DATABASE STANDARD (kg/hektar)
  // Kita simpan dalam kg/ha agar mudah dikelola, nanti dikonversi saat ditampilkan
  final Map<String, Map<String, double>> _kebutuhanHara = {
    'Padi': {'N': 120, 'P': 60, 'K': 60},
    'Jagung': {'N': 135, 'P': 48, 'K': 48},
    'Kedelai': {'N': 25, 'P': 45, 'K': 45},
    'Cabai': {'N': 120, 'P': 80, 'K': 100},
    'Tomat': {'N': 100, 'P': 80, 'K': 120},
    'Kacang Tanah': {'N': 30, 'P': 60, 'K': 50},
    'Bawang Merah': {'N': 100, 'P': 70, 'K': 80},
    'Kentang': {'N': 120, 'P': 100, 'K': 150},
    'Terong': {'N': 100, 'P': 60, 'K': 80},
    'Mentimun': {'N': 90, 'P': 50, 'K': 70},
    'Ubi Jalar': {'N': 60, 'P': 40, 'K': 100},
    'Singkong': {'N': 90, 'P': 50, 'K': 90},
    'Kacang Panjang': {'N': 40, 'P': 60, 'K': 60},
    'Bayam': {'N': 80, 'P': 40, 'K': 40},
    'Semangka': {'N': 100, 'P': 70, 'K': 110},
    
    // Tanaman Tambahan
    'Buncis': {'N': 40, 'P': 60, 'K': 50},
    'Jahe': {'N': 80, 'P': 50, 'K': 80},
    'Kunyit': {'N': 70, 'P': 40, 'K': 70},
    'Labu Siam': {'N': 80, 'P': 50, 'K': 80},
    'Melon': {'N': 110, 'P': 70, 'K': 110},
    'Pare': {'N': 90, 'P': 50, 'K': 70},
    'Pepaya': {'N': 120, 'P': 80, 'K': 120},
    'Pisang': {'N': 150, 'P': 60, 'K': 150},
    'Sawi': {'N': 100, 'P': 40, 'K': 40},
  };

  List<String> get _tanamanList => _kebutuhanHara.keys.toList()..sort();

  @override
  void dispose() {
    _luasController.dispose();
    super.dispose();
  }

  void _hitung() {
    if (_luasController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan luas lahan!')));
      return;
    }
    
    double? luas = double.tryParse(_luasController.text.replaceAll(',', '.'));
    
    if (luas == null || luas <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan angka luas yang valid!')));
      return;
    }

    final kebutuhan = _kebutuhanHara[_selectedTanaman] ?? {'N': 100, 'P': 50, 'K': 50};

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HasilKalkulatorPage(
          tanaman: _selectedTanaman,
          luasLahan: luas,
          satuan: _satuanValue == 1 ? 'Hektar' : 'Meter Persegi',
          // Kita tetap kirim data kg/hektar ke halaman hasil 
          // karena halaman hasil sudah punya rumus konversi yang benar.
          butuhN: kebutuhan['N']!,
          butuhP: kebutuhan['P']!,
          butuhK: kebutuhan['K']!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _kebutuhanHara[_selectedTanaman] ?? {'N': 0, 'P': 0, 'K': 0};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator Pupuk', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
            const Text("Pilih Tanaman", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(30),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTanaman,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: _tanamanList.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          const Icon(Icons.eco, color: Colors.green),
                          const SizedBox(width: 10),
                          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedTanaman = val!),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // --- JUDUL DIUBAH (Meter Persegi) ---
            const Text("1. Kebutuhan Hara (Per m²)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              "Standar nutrisi per meter persegi untuk $_selectedTanaman:",
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                // --- KONVERSI KE GRAM (dibagi 10) ---
                Expanded(child: _buildNutrisiBox("N", "Nitrogen", (stats['N']! / 10).toStringAsFixed(1))),
                const SizedBox(width: 12), 
                Expanded(child: _buildNutrisiBox("P", "Fosfor", (stats['P']! / 10).toStringAsFixed(1))),
                const SizedBox(width: 12),
                Expanded(child: _buildNutrisiBox("K", "Kalium", (stats['K']! / 10).toStringAsFixed(1))),
              ],
            ),

            const SizedBox(height: 30),

            const Text("Satuan Luas", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            
            Column(
              children: [
                RadioListTile(
                  title: const Text("Hektar (Ha)"),
                  value: 1, 
                  groupValue: _satuanValue, 
                  onChanged: (val) => setState(() => _satuanValue = val as int),
                  activeColor: Colors.blue,
                  contentPadding: EdgeInsets.zero,
                ),
                RadioListTile(
                  title: const Text("Meter Persegi (m²)"),
                  value: 2, 
                  groupValue: _satuanValue, 
                  onChanged: (val) => setState(() => _satuanValue = val as int),
                  activeColor: Colors.blue,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text("Luas Lahan Anda", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: IconButton(
                      icon: const Icon(Icons.remove, color: Colors.blue),
                      onPressed: () {
                        double current = double.tryParse(_luasController.text) ?? 0;
                        if (current >= 1) _luasController.text = (current - 1).toString();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: _luasController,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "0",
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.blue),
                      onPressed: () {
                        double current = double.tryParse(_luasController.text) ?? 0;
                        _luasController.text = (current + 1).toString();
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            Center(child: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                _satuanValue == 1 ? "Hektar" : "Meter Persegi (m²)", 
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)
              ),
            )),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _hitung,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, 
                  foregroundColor: Colors.white, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text("Hitung Kebutuhan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrisiBox(String symbol, String name, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50], 
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        children: [ 
          Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            // --- TAMPILKAN SATUAN GRAM/M2 ---
            child: Text("$value gr/m²", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87))
          ),
        ],
      ),
    );
  }
}