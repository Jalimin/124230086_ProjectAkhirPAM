// Lokasi file: lib/world_clock_card.dart

import 'dart:async'; // Kita butuh 'Timer'
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Kita butuh 'DateFormat'


class WorldClockCard extends StatefulWidget {
  const WorldClockCard({super.key});

  @override
  State<WorldClockCard> createState() => _WorldClockCardState();
}

class _WorldClockCardState extends State<WorldClockCard> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    // 1. Set waktu awal saat widget dibuat
    _currentTime = DateTime.now();

    // 2. Buat Timer yang akan meng-update waktu setiap 1 detik
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) { // Pastikan widget masih ada di layar
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    // 3. Hentikan timer saat widget dihancurkan (misal: pindah halaman)
    //    Ini sangat penting untuk mencegah kebocoran memori (memory leak)
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tentukan zona waktu berdasarkan UTC
    // WIB = UTC+7
    // WITA = UTC+8
    // WIT = UTC+9
    // London (BST/GMT) = UTC+0 atau UTC+1 (kita anggap UTC+0 untuk GMT)
    
    // Ambil waktu UTC sebagai patokan
    final DateTime utcTime = _currentTime.toUtc();

    // Hitung waktu di setiap zona
    final DateTime wibTime = utcTime.add(const Duration(hours: 7));
    final DateTime witaTime = utcTime.add(const Duration(hours: 8));
    final DateTime witTime = utcTime.add(const Duration(hours: 9));
    final DateTime londonTime = utcTime; // UTC+0 (GMT)

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Waktu Saat Ini (Lokal Anda)",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            // Tampilkan waktu lokal besar-besar
            Text(
              DateFormat('HH:mm:ss').format(_currentTime), // Format HH:mm:ss
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('EEEE, d MMMM y', 'id_ID').format(_currentTime), // Format Hari, Tanggal
              style: const TextStyle(fontSize: 16),
            ),
            
            const Divider(height: 24),
            
            // Tampilkan waktu dunia
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildZoneTime("WIB", wibTime),
                _buildZoneTime("WITA", witaTime),
                _buildZoneTime("WIT", witTime),
                _buildZoneTime("GMT", londonTime), // GMT (London)
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk menampilkan jam di setiap zona
  Widget _buildZoneTime(String zone, DateTime time) {
    return Column(
      children: [
        Text(
          zone,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('HH:mm').format(time), // Format HH:mm
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}