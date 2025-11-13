class EntryModel {
  String id;
  DateTime date;
  Map<String, dynamic> data;

  EntryModel({
    required this.id,
    required this.date,
    required this.data,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'data': data,
      };

  factory EntryModel.fromMap(Map<String, dynamic> map) => EntryModel(
        id: map['id'],
        date: DateTime.parse(map['date']),
        data: Map<String, dynamic>.from(map['data']),
      );
}
