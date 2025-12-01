// Lokasi file: lib/models/disease_model.dart
// (VERSI UPDATE: Menambahkan diseaseType)

class Disease {
  final int id;
  final String namaPenyakit;
  final String? diseaseType; // <-- TAMBAHAN BARU
  final String? gejala;
  final String? solusiPenanganan;
  final String? gambarPenyakitUrl;

  Disease({
    required this.id,
    required this.namaPenyakit,
    this.diseaseType, // <-- TAMBAHAN BARU
    this.gejala,
    this.solusiPenanganan,
    this.gambarPenyakitUrl,
  });

  factory Disease.fromMap(Map<String, dynamic> map) {
    return Disease(
      id: map['id'] as int,
      namaPenyakit: map['nama_penyakit'] as String,
      diseaseType: map['disease_type'] as String?, // <-- BACA DARI DB
      gejala: map['gejala'] as String?,
      solusiPenanganan: map['solusi_penanganan'] as String?,
      gambarPenyakitUrl: map['gambar_penyakit_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_penyakit': namaPenyakit,
      'disease_type': diseaseType, // <-- TAMBAHAN BARU
      'gejala': gejala,
      'solusi_penanganan': solusiPenanganan,
      'gambar_penyakit_url': gambarPenyakitUrl,
    };
  }
}