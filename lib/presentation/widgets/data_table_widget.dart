import 'package:flutter/material.dart';

class DataTableWidget extends StatelessWidget {
  final List<String> columns;
  final List<Map<String, dynamic>> rows;
  final void Function(Map<String, dynamic>) onAddRow;
  final void Function(int) onDeleteRow;

  const DataTableWidget({
    super.key,
    required this.columns,
    required this.rows,
    required this.onAddRow,
    required this.onDeleteRow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Table Headers
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor:
                WidgetStateColor.resolveWith((_) => Colors.deepPurple.shade50),
            columns: columns
                .map((col) => DataColumn(label: Text(col.toUpperCase())))
                .toList(),
            rows: rows.asMap().entries.map((entry) {
              int index = entry.key;
              var row = entry.value;
              return DataRow(cells: [
                ...columns.map((col) {
                  return DataCell(
                    Text(row[col]?.toString() ?? "-"),
                  );
                }),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => onDeleteRow(index),
                  ),
                ),
              ]);
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: () {
            Map<String, dynamic> newRow = {};
            for (var col in columns) {
              newRow[col] = "";
            }
            onAddRow(newRow);
          },
          icon: const Icon(Icons.add),
          label: const Text("Add Row"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
          ),
        )
      ],
    );
  }
}
