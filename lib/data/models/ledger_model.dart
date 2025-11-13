class LedgerModel {
  String id;
  String name;
  String note;
  DateTime createdAt;
  double total;

  LedgerModel({
    required this.id,
    required this.name,
    required this.note,
    required this.createdAt,
    this.total = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'total': total,
    };
  }

  factory LedgerModel.fromMap(Map<String, dynamic> map) {
    return LedgerModel(
      id: map['id'],
      name: map['name'],
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
      total: map['total'] ?? 0.0,
    );
  }
}
