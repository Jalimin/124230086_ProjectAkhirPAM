// Lokasi file: lib/models/user_profile_model.dart

class UserProfile {
  final String id;
  final String? namaLengkap;
  final String? nomorHp;
  final String? avatarUrl;

  // Constructor
  UserProfile({
    required this.id,
    this.namaLengkap,
    this.nomorHp,
    this.avatarUrl,
  });

  // "Penerjemah" dari data mentah Supabase (Map)
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      namaLengkap: map['nama_lengkap'] as String?,
      nomorHp: map['nomor_hp'] as String?,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  // Fungsi untuk mengubah kembali ke Map (penting untuk 'upsert')
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'nomor_hp': nomorHp,
      'avatar_url': avatarUrl,
    };
  }
}