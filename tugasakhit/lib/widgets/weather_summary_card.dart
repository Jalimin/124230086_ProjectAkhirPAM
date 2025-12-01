// Lokasi file: lib/widgets/weather_summary_card.dart
// (VERSI UPDATE: Fungsi fetchWeather jadi Public agar bisa di-refresh)

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:intl/intl.dart';

// GANTI DENGAN API KEY ANDA
const String openWeatherApiKey = '5ba71084c999bff0538aefa91d768739';

class WeatherSummaryCard extends StatefulWidget {
  const WeatherSummaryCard({super.key});

  @override
  State<WeatherSummaryCard> createState() => WeatherSummaryCardState();
}

// Hapus underscore '_' pada nama class State agar bisa diakses GlobalKey
class WeatherSummaryCardState extends State<WeatherSummaryCard> {
  bool _isLoading = true;
  String _locationName = 'Mencari lokasi...';
  double _temp = 0;
  double _tempMin = 0;
  double _tempMax = 0;
  String _sunsetTime = '--:--';
  String _conditionText = ''; 
  String _iconCode = '01d';
  String _dateString = '';

  @override
  void initState() {
    super.initState();
    fetchWeather(); // Panggil fungsi public
  }

  // Hapus underscore '_' agar fungsi ini PUBLIC
  Future<void> fetchWeather() async {
    setState(() => _isLoading = true); // Tampilkan loading saat refresh
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('GPS mati');
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) throw Exception('Izin lokasi ditolak');

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      
      try {
        List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          String district = placemarks[0].locality ?? placemarks[0].subAdministrativeArea ?? '';
          _locationName = district.isNotEmpty ? district : 'Lokasi Anda';
        }
      } catch (e) {
        _locationName = 'Lokasi Anda';
      }

      final now = DateTime.now();
      _dateString = DateFormat('d MMM', 'id_ID').format(now);

      final url = 'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$openWeatherApiKey&units=metric&lang=id';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _temp = (data['main']['temp'] as num).toDouble();
            _tempMin = (data['main']['temp_min'] as num).toDouble();
            _tempMax = (data['main']['temp_max'] as num).toDouble();
            _iconCode = data['weather'][0]['icon'];
            String desc = data['weather'][0]['description'];
            _conditionText = desc[0].toUpperCase() + desc.substring(1);
            int sunsetTimestamp = data['sys']['sunset'];
            final sunsetDate = DateTime.fromMillisecondsSinceEpoch(sunsetTimestamp * 1000);
            _sunsetTime = DateFormat('HH.mm').format(sunsetDate);
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _locationName = 'Gagal memuat cuaca');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 0,
      color: const Color(0xFFF5F5F5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).pushNamed('/cuaca');
        },
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isLoading
              ? const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)))
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("$_locationName, $_dateString", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6), 
                          Text(_conditionText, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue[800])),
                          const SizedBox(height: 6),
                          Text("${_temp.toStringAsFixed(0)}°C", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, height: 1.0, color: Colors.black)),
                          const SizedBox(height: 8),
                          Text("${_tempMax.toStringAsFixed(0)}°C / ${_tempMin.toStringAsFixed(0)}°C", style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                          const SizedBox(height: 4),
                          Text("Matahari terbenam $_sunsetTime", style: TextStyle(fontSize: 14, color: Colors.grey[800])),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Image.network('https://openweathermap.org/img/wn/$_iconCode@4x.png', width: 100, height: 100, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.cloud, size: 80, color: Colors.grey)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}