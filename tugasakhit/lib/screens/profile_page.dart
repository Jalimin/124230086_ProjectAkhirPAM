// Lokasi file: lib/screens/profile_page.dart
// KODE FULL (Support Kamera & Galeri)

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../controllers/profile_controller.dart';
import '../models/user_profile_model.dart';
import '../main.dart'; 

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _namaController = TextEditingController();
  final _hpController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    // Isi text field dengan data yang sudah dimuat controller
    final profile = context.read<ProfileController>().userProfile;
    if (profile != null) {
      _namaController.text = profile.namaLengkap ?? '';
      _hpController.text = profile.nomorHp ?? '';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  // --- 1. FUNGSI PILIH SUMBER GAMBAR (MODAL) ---
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text('Ambil Foto (Kamera)'),
                onTap: () {
                  Navigator.of(context).pop(); // Tutup menu
                  _pickAndUpload(ImageSource.camera); // Buka Kamera
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.of(context).pop(); // Tutup menu
                  _pickAndUpload(ImageSource.gallery); // Buka Galeri
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- 2. FUNGSI AMBIL & UPLOAD ---
  Future<void> _pickAndUpload(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? imageFile = await picker.pickImage(
      source: source, // Bisa Kamera / Galeri
      maxWidth: 600,  // Kompres gambar biar ringan
      maxHeight: 600,
      imageQuality: 80,
    );

    if (imageFile == null) return; // Batal
    
    final userId = supabase.auth.currentUser!.id;
    final controller = context.read<ProfileController>();
    
    // Panggil Controller untuk upload
    await controller.uploadAvatar(userId, imageFile);
    
    if (mounted) {
      if (controller.errorMessage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diperbarui!'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${controller.errorMessage}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- 3. SIMPAN TEKS ---
  Future<void> _updateProfileText() async {
    final controller = context.read<ProfileController>();
    final userId = supabase.auth.currentUser!.id;
    
    final updatedProfile = UserProfile(
      id: userId,
      namaLengkap: _namaController.text.trim(),
      nomorHp: _hpController.text.trim(),
      avatarUrl: controller.userProfile?.avatarUrl, 
    );
    
    await controller.updateProfile(updatedProfile);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileController>(
      builder: (context, controller, child) {
        
        final avatarUrl = controller.userProfile?.avatarUrl;
        // Ambil timestamp agar gambar refresh
        final int ts = controller.imageTimestamp; 

        return Scaffold(
          appBar: AppBar(
            title: const Text('Informasi Diri'),
          ),
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        // Foto Profil
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade200, width: 4),
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: (avatarUrl != null) 
                                ? NetworkImage('$avatarUrl?t=$ts') 
                                : null,
                            child: (avatarUrl == null)
                                ? const Icon(Icons.person, size: 60, color: Colors.grey)
                                : null,
                          ),
                        ),
                        
                        // Tombol Edit (Pensil)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showImagePickerOptions, // <-- Panggil Menu Pilihan
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap', 
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder()
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hpController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP', 
                      prefixIcon: Icon(Icons.phone_android), 
                      border: OutlineInputBorder()
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _updateProfileText,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              
              if (controller.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
            ],
          ),
        );
      },
    );
  }
}