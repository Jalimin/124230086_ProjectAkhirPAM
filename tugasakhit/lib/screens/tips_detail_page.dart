// Lokasi file: lib/screens/tips_detail_page.dart
// KODE FULL (Mengambil konten detail dari Database Supabase)

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Akses klien Supabase
final supabase = Supabase.instance.client;

class TipsDetailPage extends StatefulWidget {
  final String tanaman;
  final String judulMenu;

  const TipsDetailPage({
    super.key,
    required this.tanaman,
    required this.judulMenu,
  });

  @override
  State<TipsDetailPage> createState() => _TipsDetailPageState();
}

class _TipsDetailPageState extends State<TipsDetailPage> {
  String _konten = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTipContent();
  }

  // Fungsi untuk mengambil data teks panjang dari Supabase
  Future<void> _fetchTipContent() async {
    try {
      // Cari di tabel 'cultivation_tips' yang cocok dengan Tanaman & Tahap
      final data = await supabase
          .from('cultivation_tips')
          .select('content')
          .eq('plant_name', widget.tanaman)  // Misal: 'Jagung'
          .eq('stage_name', widget.judulMenu) // Misal: 'Penanaman'
          .maybeSingle(); // Ambil 1 baris saja

      if (mounted) {
        setState(() {
          if (data != null) {
            _konten = data['content']; // Isi konten dari DB
          } else {
            // Pesan jika data belum diinput di database
            _konten = 'Maaf, informasi detail mengenai "${widget.judulMenu}" untuk tanaman ${widget.tanaman} belum tersedia di database saat ini.';
          }
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Terjadi kesalahan koneksi: $error';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judulMenu, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Kecil: Nama Tanaman
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.eco, size: 16, color: Colors.green[800]),
                      const SizedBox(width: 8),
                      Text(
                        "Tanaman: ${widget.tanaman}",
                        style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),

                // Judul Besar
                Text(
                  widget.judulMenu, // Misal: "Penanaman"
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                
                const SizedBox(height: 20),

                // Tampilan Error (Jika ada)
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.red[50],
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ),

                // --- ISI KONTEN UTAMA ---
                if (_errorMessage == null)
                  Text(
                    _konten,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.8, // Spasi antar baris agar enak dibaca
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.left, // Rata kiri agar daftar bullet point rapi
                  ),
                // ------------------------

                const SizedBox(height: 40),
                
                // Kotak Info Tambahan (Footer)
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.orange[700], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Catatan: Informasi ini adalah panduan umum. Selalu sesuaikan dengan kondisi lahan dan cuaca di daerah Anda.",
                        style: TextStyle(fontSize: 13, color: Colors.grey[600], fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }
}