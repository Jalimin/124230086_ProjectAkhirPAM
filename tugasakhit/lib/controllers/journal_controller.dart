// Lokasi file: lib/controllers/journal_controller.dart
// VERSI FULL (Dengan Fitur Search)

import 'package:flutter/material.dart';
import '../models/journal_model.dart';
import '../repositories/journal_repository.dart';
import '../services/notification_service.dart';

class JournalController with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  
  // Data Mentah (Semua Jurnal)
  List<Journal> _allJournals = [];
  
  // Query Pencarian
  String _searchQuery = '';

  final JournalRepository _repository = JournalRepository();
  final NotificationService _notifService = NotificationService();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // --- GETTER PINTAR UNTUK SEARCH ---
  // Ini yang akan dipanggil oleh UI.
  // Jika ada query, dia akan memfilter _allJournals.
  // Jika kosong, dia mengembalikan semua.
  List<Journal> get journals {
    if (_searchQuery.isEmpty) {
      return _allJournals;
    } else {
      return _allJournals.where((journal) {
        final titleLower = journal.title.toLowerCase();
        final plantLower = journal.plantType.toLowerCase();
        final queryLower = _searchQuery.toLowerCase();
        
        return titleLower.contains(queryLower) || plantLower.contains(queryLower);
      }).toList();
    }
  }

  // Fungsi untuk Update Query dari UI
  void search(String query) {
    _searchQuery = query;
    notifyListeners(); // Update UI otomatis
  }

  // --- AMBIL DATA ---
  Future<void> fetchJournals() async {
    _isLoading = true;
    try {
      _allJournals = await _repository.getJournals();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // --- TAMBAH JURNAL ---
  Future<void> addJournal({
    required String title,
    required String plantType,
    required DateTime plantingDate,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.addJournal(
        title: title,
        plantType: plantType,
        plantingDate: plantingDate,
        notes: notes,
      );

      // Matikan loading
      _isLoading = false;
      notifyListeners();

      // Proses Background
      _refreshAndSchedule(plantType, title);

    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _refreshAndSchedule(String plantType, String title) async {
    try {
      // Refresh Data
      _allJournals = await _repository.getJournals();
      notifyListeners();

      // Notifikasi Instan
      int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await _notifService.showInstantNotification(
        id: notifId,
        title: "Berhasil! ",
        body: "Jurnal '$title' ($plantType) telah ditambahkan.",
      );
    } catch (e) {
      print("Background error: $e");
    }
  }

  // --- UPDATE JURNAL ---
  Future<void> updateJournal({
    required int id,
    required String title,
    required String plantType,
    required DateTime plantingDate,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.updateJournal(
        id: id,
        title: title,
        plantType: plantType,
        plantingDate: plantingDate,
        notes: notes,
      );

      // Refresh Data
      _allJournals = await _repository.getJournals();
      _isLoading = false;
      notifyListeners();

      // Notifikasi Update
      int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await _notifService.showInstantNotification(
        id: notifId,
        title: "Diperbarui! ",
        body: "Jurnal '$title' ($plantType) telah diperbarui.",
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // --- HAPUS JURNAL ---
  Future<void> deleteJournal(int id) async {
    try {
      // Hapus dari list lokal
      _allJournals.removeWhere((item) => item.id == id);
      notifyListeners();

      // Hapus dari DB
      await _repository.deleteJournal(id);
      
      // Notifikasi Hapus
      int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000; 
      await _notifService.showInstantNotification(
        id: notifId,
        title: "Dihapus ",
        body: "Catatan jurnal berhasil dihapus.",
      );
    } catch (e) {
      fetchJournals();
      _errorMessage = "Gagal menghapus: $e";
      notifyListeners();
    }
  }
}