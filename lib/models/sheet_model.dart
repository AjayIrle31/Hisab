import 'package:hive/hive.dart';
import 'entry_model.dart';

part 'sheet_model.g.dart';

@HiveType(typeId: 0)
class SheetModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<SheetColumn> columns;

  @HiveField(3)
  List<EntryModel> rows;

  @HiveField(4)
  DateTime updatedAt;

  SheetModel({
    required this.id,
    required this.name,
    List<SheetColumn>? columns,
    List<EntryModel>? rows,
    DateTime? updatedAt,
  })  : columns = columns ?? [],
        rows = rows ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'columns': columns.map((c) => c.toMap()).toList(),
        'rows': rows.map((r) => r.toMap()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SheetModel.fromMap(Map<String, dynamic> m) => SheetModel(
        id: m['id'] as String,
        name: m['name'] as String,
        columns: (m['columns'] as List<dynamic>?)
                ?.map((e) => SheetColumn.fromMap(Map<String, dynamic>.from(e)))
                .toList() ??
            [],
        rows: (m['rows'] as List<dynamic>?)
                ?.map((e) => EntryModel.fromMap(Map<String, dynamic>.from(e)))
                .toList() ??
            [],
        updatedAt: m['updatedAt'] != null
            ? DateTime.parse(m['updatedAt'] as String)
            : DateTime.now(),
      );
}

@HiveType(typeId: 1)
class SheetColumn {
  @HiveField(0)
  String key; // unique key for column

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isNumeric;

  // New: data type for the column (text, number, date, image)
  @HiveField(3)
  DataType dataType;

  // New: simple aggregation/calculation type for totals
  @HiveField(4)
  ColumnCalculation calculation;

  // New: optional formula for custom calculations (e.g. "c0 + c1 / c2")
  @HiveField(5)
  String? formula;

  SheetColumn({
    required this.key,
    required this.title,
    this.isNumeric = false,
    this.dataType = DataType.text,
    this.calculation = ColumnCalculation.none,
    this.formula,
  });

  Map<String, dynamic> toMap() => {
        'key': key,
        'title': title,
        'isNumeric': isNumeric,
        'dataType': dataType.index,
        'calculation': calculation.index,
        'formula': formula,
      };

  factory SheetColumn.fromMap(Map<String, dynamic> m) => SheetColumn(
        key: m['key'] as String,
        title: m['title'] as String,
        isNumeric: m['isNumeric'] as bool? ?? false,
        dataType: m['dataType'] != null
            ? DataType.values[m['dataType'] as int]
            : DataType.text,
        calculation: m['calculation'] != null
            ? ColumnCalculation.values[m['calculation'] as int]
            : ColumnCalculation.none,
        formula: m['formula'] as String?,
      );
}

// Column data types
enum DataType { text, number, date, image }

// Simple calculation types for column totals. "custom" allows a small expression
// using other column keys (e.g. "c0 + c1 / c2").
enum ColumnCalculation { none, sum, avg, custom }
