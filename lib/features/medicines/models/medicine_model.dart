
class Medicine {
  final int? id;
  final String name;
  final String dose;
  final String time;
  final String notes;

  Medicine({
    this.id,
    required this.name,
    required this.dose,
    required this.time,
    this.notes = '',
  });

  // Convert Medicine Object to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dose': dose,
      'time': time,
      'notes': notes,
    };
  }

  // Convert SQLite Map to Medicine Object
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'] as int?,
      name: map['name'] as String,
      dose: map['dose'] as String,
      time: map['time'] as String,
      notes: map['notes'] as String? ?? '',
    );
  }
}
