import 'package:hive/hive.dart';
import 'cell.dart';

part 'entry_model.g.dart';

@HiveType(typeId: 2)
class EntryModel extends HiveObject {
  @HiveField(0)
  Map<String, Cell> values;

  @HiveField(1)
  String? imagePath;

  EntryModel({Map<String, Cell>? values, this.imagePath})
      : values = values ?? {};

  Map<String, dynamic> toMap() => {
        'values': values.map((k, v) => MapEntry(k, v.toMap())),
        'imagePath': imagePath,
      };

  factory EntryModel.fromMap(Map<String, dynamic> m) => EntryModel(
        values: (m['values'] as Map<String, dynamic>? ?? {}).map(
            (k, v) => MapEntry(k, Cell.fromMap(Map<String, dynamic>.from(v)))),
        imagePath: m['imagePath'] as String?,
      );
}
