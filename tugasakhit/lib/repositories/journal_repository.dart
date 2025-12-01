// Lokasi file: lib/repositories/journal_repository.dart

import '../models/journal_model.dart';
import '../main.dart'; // Butuh 'supabase' client

class JournalRepository {
  
  // --- BACA DATA (READ) ---
  Future<List<Journal>> getJournals() async {
    try {
      final userId = supabase.auth.currentUser!.id;
      
      final data = await supabase
          .from('farming_journals')
          .select()
          .eq('user_id', userId) // Hanya ambil data milik user ini
          .order('planting_date', ascending: false); // Urutkan dari yang terbaru

      return data.map((item) => Journal.fromMap(item)).toList();
    } catch (e) {
      throw Exception('Gagal mengambil jurnal: $e');
    }
  }

  // --- TAMBAH DATA (CREATE) ---
  Future<void> addJournal({
    required String title,
    required String plantType,
    required DateTime plantingDate,
    String? notes,
  }) async {
    try {
      final userId = supabase.auth.currentUser!.id;
      
      await supabase.from('farming_journals').insert({
        'user_id': userId,
        'title': title,
        'plant_type': plantType,
        'planting_date': plantingDate.toIso8601String(),
        'notes': notes,
      });
    } catch (e) {
      throw Exception('Gagal menyimpan jurnal: $e');
    }
  }

  // --- UPDATE DATA (UPDATE) ---
  Future<void> updateJournal({
    required int id,
    required String title,
    required String plantType,
    required DateTime plantingDate,
    String? notes,
  }) async {
    try {
      await supabase.from('farming_journals').update({
        'title': title,
        'plant_type': plantType,
        'planting_date': plantingDate.toIso8601String(),
        'notes': notes,
      }).eq('id', id);
    } catch (e) {
      throw Exception('Gagal mengupdate jurnal: $e');
    }
  }

  // --- HAPUS DATA (DELETE) ---
  Future<void> deleteJournal(int id) async {
    try {
      await supabase.from('farming_journals').delete().eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus jurnal: $e');
    }
  }
}