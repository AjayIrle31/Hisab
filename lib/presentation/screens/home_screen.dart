import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/ledger_model.dart';
import '../widgets/ledger_card.dart';
import 'add_ledger_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<LedgerModel> ledgers = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hisaab"),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: ledgers.isEmpty
          ? const Center(
              child: Text(
                "No ledgers yet.\nTap + to create one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: ledgers.length,
              itemBuilder: (context, index) {
                return LedgerCard(
                  ledger: ledgers[index],
                  onTap: () {
                    // Later we’ll open the ledger entries page
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, size: 28),
        onPressed: () async {
          final newLedger = await Get.to(() => const AddLedgerScreen());
          if (newLedger != null && newLedger is LedgerModel) {
            setState(() => ledgers.add(newLedger));
          }
        },
      ),
    );
  }
}
