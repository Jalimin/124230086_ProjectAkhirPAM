// Lokasi file: lib/controllers/profile_controller.dart
// VERSI CACHE PINTAR (Hanya reload jika ada perubahan)

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart';
import '../repositories/profile_repository.dart';

class ProfileController with ChangeNotifier {
  
  bool _isLoading = false;
  String? _errorMessage;
  UserProfile? _userProfile;
  
  // Trik Cache Pintar: Hanya berubah saat upload sukses
  int _imageTimestamp = DateTime.now().millisecondsSinceEpoch;

  final ProfileRepository _repository = ProfileRepository();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserProfile? get userProfile => _userProfile;
  int get imageTimestamp => _imageTimestamp; // Getter untuk UI

  // 1. Ambil data profil
  Future<void> fetchProfile(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userProfile = await _repository.getProfile(userId);
    } catch (error) {
      _errorMessage = error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // 2. Simpan data teks
  Future<void> updateProfile(UserProfile profile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateProfile(profile);
      _userProfile = profile;
    } catch (error) {
      _errorMessage = error.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
  
  // 3. Upload Foto Profil
  Future<void> uploadAvatar(String userId, XFile imageFile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final avatarUrl = await _repository.uploadAvatar(userId, imageFile);
      
      final updatedProfile = UserProfile(
        id: userId,
        namaLengkap: _userProfile?.namaLengkap,
        nomorHp: _userProfile?.nomorHp,
        avatarUrl: avatarUrl,
      );
      
      await _repository.updateProfile(updatedProfile);
      _userProfile = updatedProfile;
      
      // --- UPDATE TIMESTAMP (Hanya di sini!) ---
      // Ini akan memaksa UI memuat ulang gambar karena URL-nya berubah
      _imageTimestamp = DateTime.now().millisecondsSinceEpoch; 

    } catch (error) {
      _errorMessage = error.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // 4. Logout
  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
  }
}