import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/ledger_model.dart';
import 'package:uuid/uuid.dart';

class AddLedgerScreen extends StatefulWidget {
  const AddLedgerScreen({super.key});

  @override
  State<AddLedgerScreen> createState() => _AddLedgerScreenState();
}

class _AddLedgerScreenState extends State<AddLedgerScreen> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController noteCtrl = TextEditingController();

  void saveLedger() {
    if (nameCtrl.text.trim().isEmpty) {
      Get.snackbar("Error", "Please enter ledger name",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    final ledger = LedgerModel(
      id: const Uuid().v4(),
      name: nameCtrl.text.trim(),
      note: noteCtrl.text.trim(),
      createdAt: DateTime.now(),
    );
    Get.back(result: ledger);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Ledger"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Ledger Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: "Notes (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: saveLedger,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
