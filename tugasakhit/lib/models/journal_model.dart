// Lokasi file: lib/models/journal_model.dart

class Journal {
  final int id;
  final String userId;
  final String title;
  final String plantType;
  final DateTime plantingDate;
  final String? notes;

  Journal({
    required this.id,
    required this.userId,
    required this.title,
    required this.plantType,
    required this.plantingDate,
    this.notes,
  });

  factory Journal.fromMap(Map<String, dynamic> map) {
    return Journal(
      id: map['id'] as int,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      plantType: map['plant_type'] as String,
      plantingDate: DateTime.parse(map['planting_date'] as String),
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId, // ID biasanya auto-generated, tapi user_id butuh saat insert
      'title': title,
      'plant_type': plantType,
      'planting_date': plantingDate.toIso8601String(),
      'notes': notes,
    };
  }
}