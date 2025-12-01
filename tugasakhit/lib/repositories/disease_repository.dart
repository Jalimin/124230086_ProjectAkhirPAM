// Lokasi file: lib/repositories/disease_repository.dart
import '../models/disease_model.dart';
import '../main.dart'; // Butuh akses variabel 'supabase' dari main.dart

class DiseaseRepository {

  // --- FUNGSI 1: UNTUK KATALOG (Hama & Penyakit) ---
  // Mengambil semua penyakit, diurutkan dari A-Z
  Future<List<Disease>> getAllDiseases() async {
    try {
      final data = await supabase
          .from('diseases')
          .select()
          .order('nama_penyakit', ascending: true);

      return data.map((item) => Disease.fromMap(item)).toList();
    } catch (error) {
      throw Exception('Gagal mengambil data penyakit: $error');
    }
  }

  // --- FUNGSI 2: UNTUK DIAGNOSIS (Sistem Pakar) ---
  // Mencari penyakit yang 'gejala_tags'-nya COCOK dengan pilihan user
  Future<List<Disease>> findDiseasesByTags(List<String> tags) async {
    if (tags.isEmpty) return []; // Kalau gak ada yang dicentang, balikin kosong
    
    try {
      // PENTING: Gunakan .overlaps() untuk mencocokkan Array di Supabase
      final data = await supabase
          .from('diseases')
          .select()
          .overlaps('gejala_tags', tags); 
          
      return data.map((item) => Disease.fromMap(item)).toList();

    } catch (error) {
      throw Exception('Gagal mendiagnosis: $error');
    }
  }
}