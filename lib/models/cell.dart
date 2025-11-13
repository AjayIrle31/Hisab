import 'package:hive/hive.dart';

part 'cell.g.dart';

@HiveType(typeId: 5)
class Cell extends HiveObject {
  @HiveField(0)
  String? formula; // e.g. "=A1+B2" (store without validation)

  @HiveField(1)
  dynamic value; // primitive types: num, String, bool, Date ISO string

  @HiveField(2)
  String? format;

  Cell({this.formula, this.value, this.format});

  Map<String, dynamic> toMap() => {
        'formula': formula,
        'value': value,
        'format': format,
      };

  factory Cell.fromMap(Map<String, dynamic> m) => Cell(
        formula: m['formula'] as String?,
        value: m['value'],
        format: m['format'] as String?,
      );
}
