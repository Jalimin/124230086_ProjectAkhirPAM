// Lokasi file: lib/screens/tips_budidaya_page.dart
// KODE FULL (FIX OVERFLOW di Header)

import 'package:flutter/material.dart';
import 'tips_detail_page.dart'; 

class TipsBudidayaPage extends StatefulWidget {
  const TipsBudidayaPage({super.key});

  @override
  State<TipsBudidayaPage> createState() => _TipsBudidayaPageState();
}

class _TipsBudidayaPageState extends State<TipsBudidayaPage> {
  // Default bisa tetap Jagung atau ganti ke 'Bawang Merah'
  String _selectedTanaman = 'Jagung'; 
  
  // --- DAFTAR TANAMAN (SUDAH URUT ABJAD A-Z) ---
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tips Budidaya', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER PILIH TANAMAN (YANG DIPERBAIKI)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // --- PERBAIKAN: Bungkus Text dengan Flexible ---
                  const Flexible(
                    child: Text(
                      "Tips budidaya untuk:",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      overflow: TextOverflow.ellipsis, // Beri '...' jika kepanjangan
                    ),
                  ),
                  // -----------------------------------------------
                  
                  const SizedBox(width: 10), // Beri jarak sedikit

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
                        items: _tanamanList.toSet().toList().map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Row(
                              mainAxisSize: MainAxisSize.min, // Agar tidak lebar sendiri
                              children: [
                                Icon(Icons.eco, color: Colors.green[700], size: 18),
                                const SizedBox(width: 8),
                                Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedTanaman = val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // LIST MENU
            _buildMenuItem("Pemilihan Tanaman", Icons.eco_outlined),
            _buildMenuItem("Pemilihan Lokasi", Icons.fence_outlined),
            _buildMenuItem("Persiapan Lahan", Icons.agriculture_outlined),
            _buildMenuItem("Penanaman", Icons.grass), 
            _buildMenuItem("Penyiangan", Icons.cut_outlined),
            _buildMenuItem("Irigasi", Icons.water_drop_outlined),
            _buildMenuItem("Pemupukan Organik", Icons.nature_people_outlined),
            _buildMenuItem("Pemupukan Kimiawi", Icons.science_outlined),
            _buildMenuItem("Tindakan Pencegahan", Icons.shield_outlined),
            _buildMenuItem("Panen", Icons.shopping_basket_outlined),
            _buildMenuItem("Pasca Panen", Icons.inventory_2_outlined),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(String title, IconData icon) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: CircleAvatar(
            backgroundColor: Colors.green[50],
            radius: 24,
            child: Icon(icon, color: Colors.green[800], size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TipsDetailPage(
                  tanaman: _selectedTanaman,
                  judulMenu: title,
                ),
              ),
            );
          },
        ),
        const Divider(height: 1, indent: 70, endIndent: 20),
      ],
    );
  }
}