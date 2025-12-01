// Lokasi file: lib/controllers/disease_controller.dart
// KODE FULL LENGKAP (Gabungan Fitur Kamus + Sistem Pakar)

import 'package:flutter/material.dart';
import '../models/disease_model.dart';
import '../repositories/disease_repository.dart';

class DiseaseController with ChangeNotifier {
  
  // --- State Umum ---
  bool _isLoading = false;
  String? _errorMessage;
  final DiseaseRepository _repository = DiseaseRepository();

  // --- State untuk KAMUS (Daftar Penyakit) ---
  List<Disease> _allDiseases = [];       // Semua data mentah
  List<Disease> _filteredDiseases = [];  // Data hasil search

  // --- State untuk SISTEM PAKAR (Hasil Diagnosis) ---
  List<Disease> _diagnosisResults = [];

  // --- Getters (Agar UI bisa baca) ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Getter untuk Kamus (DiagnosisPage)
  List<Disease> get filteredDiseases => _filteredDiseases;
  
  // Getter untuk Hasil Diagnosis (DiagnosisResultsPage)
  List<Disease> get diagnosisResults => _diagnosisResults;


  // ==========================================
  // BAGIAN 1: LOGIKA KAMUS (Untuk DiagnosisPage)
  // ==========================================

  // 1. Ambil SEMUA data (Dipanggil saat DiagnosisPage dibuka)
  Future<void> fetchAllDiseases() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); 

    try {
      _allDiseases = await _repository.getAllDiseases();
      // Awalnya, list yang ditampilkan = semua data
      _filteredDiseases = _allDiseases; 
    } catch (error) {
      _errorMessage = error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. Filter data (Dipanggil saat mengetik di Search Bar)
  void filterDiseases(String query) {
    if (query.isEmpty) {
      _filteredDiseases = _allDiseases;
    } else {
      _filteredDiseases = _allDiseases.where((disease) {
        final name = disease.namaPenyakit.toLowerCase();
        final symptoms = disease.gejala?.toLowerCase() ?? '';
        final queryLower = query.toLowerCase();
        
        // Cari di nama ATAU gejala
        return name.contains(queryLower) || symptoms.contains(queryLower);
      }).toList();
    }
    notifyListeners();
  }


  // ==========================================
  // BAGIAN 2: LOGIKA SISTEM PAKAR (Untuk DiagnosisFlowPage)
  // ==========================================

  // 3. Cari berdasarkan Tags (Dipanggil setelah pilih gejala)
  Future<void> findDiagnosis(List<String> tags) async {
    _isLoading = true;
    _errorMessage = null;
    _diagnosisResults = []; // Kosongkan hasil lama
    notifyListeners();

    try {
      // Panggil repository dengan tags
      _diagnosisResults = await _repository.findDiseasesByTags(tags);
    } catch (error) {
      _errorMessage = error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}