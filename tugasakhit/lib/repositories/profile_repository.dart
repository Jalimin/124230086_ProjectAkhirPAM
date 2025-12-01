// Lokasi file: lib/repositories/profile_repository.dart

import 'dart:io'; // Dibutuhkan untuk 'File'
import 'package:image_picker/image_picker.dart'; // Sebenarnya ini logic UI, tapi kita taruh di sini dulu
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart'; // <-- Impor "Cetakan" kita
final supabase = Supabase.instance.client;

class ProfileRepository {
  
  // --- READ (BACA) ---
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final data = await supabase
          .from('profiles')
          .select('id, nama_lengkap, nomor_hp, avatar_url')
          .eq('id', userId)
          .maybeSingle();

      if (data == null) {
        return null; // Pengguna belum punya profil
      }
      
      // Kembalikan data bersih
      return UserProfile.fromMap(data);

    } catch (error) {
      throw Exception('Gagal mengambil profil: $error');
    }
  }

  // --- UPDATE (SIMPAN DATA TEKS) ---
  Future<void> updateProfile(UserProfile profile) async {
    try {
      // Kita pakai 'toMap()' yang sudah kita buat
      await supabase
          .from('profiles')
          .upsert(profile.toMap()); 
    } catch (error) {
      throw Exception('Gagal update profil: $error');
    }
  }

  // --- UPDATE (UPLOAD FOTO) ---
  Future<String> uploadAvatar(String userId, XFile imageFile) async {
    try {
      final file = File(imageFile.path);
      final fileExt = imageFile.path.split('.').last;
      // Path unik: avatars/[USER_ID]/avatar.png
      final String filePath = '$userId/avatar.$fileExt'; 

      // 1. Upload ke Storage
      await supabase.storage
          .from('avatars')
          .upload(
            filePath,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      // 2. Dapatkan URL publiknya
      final String publicUrl = supabase.storage
          .from('avatars')
          .getPublicUrl(filePath);
          
      return publicUrl;

    } on StorageException catch (error) {
      throw Exception('Error upload storage: ${error.message}');
    } catch (error) {
      throw Exception('Error tidak terduga saat upload: $error');
    }
  }
}