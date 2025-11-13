import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/entry_model.dart';
import '../widgets/data_table_widget.dart';

class LedgerSheetScreen extends StatefulWidget {
  final String ledgerName;
  const LedgerSheetScreen({super.key, required this.ledgerName});

  @override
  State<LedgerSheetScreen> createState() => _LedgerSheetScreenState();
}

class _LedgerSheetScreenState extends State<LedgerSheetScreen> {
  List<String> columns = [];
  List<EntryModel> entries = [];
  TextEditingController columnCtrl = TextEditingController();

  void addColumn() {
    if (columnCtrl.text.trim().isEmpty) return;
    setState(() => columns.add(columnCtrl.text.trim()));
    columnCtrl.clear();
  }

  void addRow(Map<String, dynamic> newRow) {
    setState(() {
      entries.add(
        EntryModel(id: const Uuid().v4(), date: DateTime.now(), data: newRow),
      );
    });
  }

  void deleteRow(int index) {
    setState(() => entries.removeAt(index));
  }

  double calculateTotal(String colName) {
    double total = 0;
    for (var entry in entries) {
      var value = entry.data[colName];
      if (value != null && value.toString().isNotEmpty) {
        total += double.tryParse(value.toString()) ?? 0;
      }
    }
    return total;
  }

  void showTotalDialog() {
    if (columns.isEmpty) {
      Get.snackbar("Error", "No columns available to total");
      return;
    }

    Get.defaultDialog(
      title: "Select Column to Total",
      content: Column(
        children: columns.map((col) {
          return ListTile(
            title: Text(col),
            onTap: () {
              final total = calculateTotal(col);
              Get.back();
              Get.snackbar("Total for $col", "₹${total.toStringAsFixed(2)}",
                  backgroundColor: Colors.deepPurple, colorText: Colors.white);
            },
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ledgerName),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate),
            onPressed: showTotalDialog,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: columnCtrl,
                      decoration: const InputDecoration(
                        labelText: "Add Column Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: addColumn,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple),
                    child: const Text("Add"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              columns.isEmpty
                  ? const Text(
                      "No columns added yet.\nUse above field to add columns.",
                      textAlign: TextAlign.center,
                    )
                  : DataTableWidget(
                      columns: columns,
                      rows: entries.map((e) => e.data).toList(),
                      onAddRow: addRow,
                      onDeleteRow: deleteRow,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
