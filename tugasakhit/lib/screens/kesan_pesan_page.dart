// Lokasi file: lib/screens/kesan_pesan_page.dart
// VERSI BERSIH (Hanya 2 Kartu)

import 'package:flutter/material.dart';

class KesanPesanPage extends StatelessWidget {
  const KesanPesanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kesan & Pesan', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            // --- 1. KARTU KESAN ---
            _buildCard(
              title: "Kesan",
              // GANTI TEKS KESAN ANDA DI SINI
              content: "Jujur, mata kuliah Pak Bagus ini sangat memorable. Benar-benar mengajarkan saya arti kesabaran dan keikhlasan yang hakiki. Saking 'asik'-nya materi Bapak, saya jadi lupa kalau manusia itu sebenarnya butuh tidur. Luar biasa, Pak, mata kuliah ini sukses mengubah siklus hidup saya: dulu saya manusia nokturnal, sekarang berevolusi jadi manusia immortal (nggak tidur sama sekali). Selain itu, tugas-tugas Bapak juga melatih iman dan takwa saya, karena saya jadi jauh lebih rajin berdoa tiap kali mau compile program. Tapi nggak apa-apa kok Pak, saya suka tantangan, apalagi tantangan menahan nangis.",
              icon: Icons.sentiment_satisfied_alt,
              color: Colors.blue,
            ),

            const SizedBox(height: 24),

            // --- 2. KARTU PESAN ---
            _buildCard(
              title: "Pesan",
              // GANTI TEKS PESAN ANDA DI SINI
              content: "Untuk Pak Bagus, kalau bisa ke depannya deadline tugas dibuat lebih mendadak lagi Pak. Misalnya dikasih pagi, dikumpul siang, biar hidup kami makin 'greget'. Terlepas dari itu, sehat selalu ya Pak. Tolong jangan ragu untuk ngasih saya nilai A, anggap saja itu sebagai ganti rugi waktu tidur saya yang hilang dan kompensasi kerusakan mental selama satu semester ini. Terima kasih, Pak!",
              icon: Icons.lightbulb_outline,
              color: Colors.green,
            ),
            
            // (Footer "Dibuat dengan..." sudah dihapus)
          ],
        ),
      ),
    );
  }

  // Widget Helper agar kodenya rapi
  Widget _buildCard({required String title, required String content, required IconData icon, required Color color}) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6, 
                color: Colors.black87,
              ),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}