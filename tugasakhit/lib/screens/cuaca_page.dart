// Lokasi file: lib/screens/cuaca_page.dart
// KODE FULL (Legenda Penyemprotan Ada + Tombol Pengingat Dihapus)

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:geocoding/geocoding.dart' as geo;

// GANTI DENGAN API KEY ANDA
const String openWeatherApiKey = '5ba71084c999bff0538aefa91d768739';

final supabase = Supabase.instance.client;

class CuacaPage extends StatefulWidget {
  const CuacaPage({super.key});

  @override
  State<CuacaPage> createState() => _CuacaPageState();
}

class _CuacaPageState extends State<CuacaPage> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _weatherData;
  String _locationName = 'Mencari lokasi...';
  
  Map<String, dynamic>? _rekomendasiPupukHariIni;
  bool _isUnsafeToFertilize = false;

  @override
  void initState() {
    super.initState();
    _fetchOneCallWeather();
  }

  Future<void> _fetchOneCallWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isUnsafeToFertilize = false;
    });

    try {
      // 1. Lokasi
      Position position = await _determinePosition();
      try {
        List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          _locationName = placemarks[0].locality ?? placemarks[0].subAdministrativeArea ?? 'Lokasi Anda';
        }
      } catch (_) {}

      // 2. API Call
      final lat = position.latitude;
      final lon = position.longitude;
      final url = 'https://api.openweathermap.org/data/3.0/onecall?lat=$lat&lon=$lon&exclude=minutely,alerts&appid=$openWeatherApiKey&units=metric&lang=id';
      
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Logika Analisis Risiko 3 Hari (Untuk Warna Kartu Bawah)
        final List<dynamic> daily = data['daily'];
        for (int i = 1; i <= 3 && i < daily.length; i++) {
          String condition = daily[i]['weather'][0]['main'];
          if (condition == 'Rain' || condition == 'Thunderstorm') {
            _isUnsafeToFertilize = true; 
            break; 
          }
        }

        await _fetchRekomendasiPupuk(data['current']['weather'][0]['main']);

        if (mounted) {
          setState(() {
            _weatherData = data;
            _isLoading = false;
          });
        }
      } else {
        if (response.statusCode == 401) throw Exception('API Key belum aktif.');
        throw Exception('Gagal memuat data cuaca.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchRekomendasiPupuk(String condition) async {
    try {
      final data = await supabase
          .from('fertilizer_recommendations')
          .select('rekomendasi_teks')
          .eq('kondisi_cuaca', condition)
          .maybeSingle();
      if (mounted) setState(() => _rekomendasiPupukHariIni = data);
    } catch (_) {}
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('GPS mati');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) throw Exception('Izin lokasi ditolak');
    
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Detail Cuaca & Tani", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCurrentWeather(),
                      const SizedBox(height: 24),
                      _buildForecast6Days(),
                      const SizedBox(height: 24),
                      
                      // WIDGET PENYEMPROTAN (Dengan Keterangan)
                      _buildSprayingAdvice(),
                      
                      const SizedBox(height: 24),
                      
                      // WIDGET REKOMENDASI (Tanpa Tombol Pengingat)
                      _buildUnifiedFertilizerCard(),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCurrentWeather() {
    final current = _weatherData!['current'];
    final temp = (current['temp'] as num).toDouble().toStringAsFixed(0);
    final minTemp = (_weatherData!['daily'][0]['temp']['min'] as num).toStringAsFixed(0);
    final maxTemp = (_weatherData!['daily'][0]['temp']['max'] as num).toStringAsFixed(0);
    final iconCode = current['weather'][0]['icon'];
    final sunsetUnix = current['sunset'];
    final sunsetTime = DateFormat('HH.mm').format(DateTime.fromMillisecondsSinceEpoch(sunsetUnix * 1000));
    final dateString = DateFormat('d MMM', 'id_ID').format(DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Kecamatan $_locationName, $dateString", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(temp + "°C", style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, height: 1.2)),
                Text("$minTemp°C / $maxTemp°C", style: const TextStyle(fontSize: 14, color: Colors.grey)),
                Text("Matahari terbenam $sunsetTime", style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.water_drop, size: 16),
                    const SizedBox(width: 4),
                    Text("${current['humidity']}%", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(width: 10),
          Image.network('https://openweathermap.org/img/wn/$iconCode@4x.png', width: 120, height: 120, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _buildForecast6Days() {
    final daily = _weatherData!['daily'] as List;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("6 hari berikutnya", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Container(
          height: 140,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            itemBuilder: (context, index) {
              final day = daily[index + 1];
              final date = DateTime.fromMillisecondsSinceEpoch(day['dt'] * 1000);
              final dayName = DateFormat('EEE', 'id_ID').format(date);
              final icon = day['weather'][0]['icon'];
              final temp = (day['temp']['day'] as num).toStringAsFixed(0);
              return Padding(
                padding: const EdgeInsets.only(right: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Image.network('https://openweathermap.org/img/wn/$icon@2x.png', width: 40, height: 40),
                    const SizedBox(height: 8),
                    Text("$temp°C", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSprayingAdvice() {
    final hourly = _weatherData!['hourly'] as List;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Waktu Penyemprotan (12 Jam)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Container(
          // Tinggi ditambah untuk memuat legenda
          height: 190, 
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Kondisi penyemprotan:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final hourData = hourly[index];
                    final time = DateTime.fromMillisecondsSinceEpoch(hourData['dt'] * 1000);
                    final hourString = index == 0 ? "Sekarang" : DateFormat('h a').format(time);
                    
                    String condition = hourData['weather'][0]['main'];
                    double windSpeed = (hourData['wind_speed'] as num).toDouble();
                    Color statusColor;
                    IconData statusIcon;
                    
                    if (condition == 'Rain' || condition == 'Thunderstorm') {
                      statusColor = Colors.red.shade100; statusIcon = Icons.close; 
                    } else if (windSpeed > 5 || condition == 'Clouds') {
                      statusColor = Colors.orange.shade100; statusIcon = Icons.priority_high; 
                    } else {
                      statusColor = Colors.green.shade100; statusIcon = Icons.check; 
                    }
                    Color iconColor = statusColor == Colors.green.shade100 ? Colors.green : (statusColor == Colors.red.shade100 ? Colors.red : Colors.orange);

                    return Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Column(
                        children: [
                          CircleAvatar(backgroundColor: statusColor, radius: 18, child: Icon(statusIcon, color: iconColor, size: 20)),
                          const SizedBox(height: 8),
                          Text(hourString, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 12),
              const Divider(),
              
              // --- LEGENDA / KETERANGAN SIMBOL ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLegend(Colors.green.shade100, Icons.check, Colors.green, "Optimal"),
                  _buildLegend(Colors.orange.shade100, Icons.priority_high, Colors.orange, "Sedang"),
                  _buildLegend(Colors.red.shade100, Icons.close, Colors.red, "Tdk Disarankan"),
                ],
              )
              // ----------------------------------
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(Color bgColor, IconData icon, Color iconColor, String label) {
    return Row(
      children: [
        CircleAvatar(backgroundColor: bgColor, radius: 10, child: Icon(icon, size: 12, color: iconColor)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildUnifiedFertilizerCard() {
    String title;
    String content;
    Color bgColor;
    Color borderColor;
    Color iconColor;
    IconData icon;

    if (_isUnsafeToFertilize) {
      title = "DILARANG MEMUPUK";
      content = "Peringatan: Hujan diprediksi turun dalam 3 hari ke depan. Pemupukan saat ini tidak efektif.";
      bgColor = Colors.red.shade50;
      borderColor = Colors.red.shade200;
      iconColor = Colors.red;
      icon = Icons.warning_amber_rounded;
    } else {
      title = "DISARANKAN MEMUPUK";
      content = _rekomendasiPupukHariIni?['rekomendasi_teks'] ?? "Cuaca mendukung. Kondisi cerah/berawan sangat baik.";
      bgColor = Colors.blue.shade50;
      borderColor = Colors.blue.shade200;
      iconColor = Colors.blue;
      icon = Icons.check_circle_outline;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Rekomendasi Pemupukan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: iconColor, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(content, style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}