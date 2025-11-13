import 'package:flutter/material.dart';
import '../../data/models/ledger_model.dart';

class LedgerCard extends StatelessWidget {
  final LedgerModel ledger;
  final VoidCallback? onTap;

  const LedgerCard({
    super.key,
    required this.ledger,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(
          ledger.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(
          ledger.note.isNotEmpty ? ledger.note : "No notes",
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: Text(
          "₹${ledger.total.toStringAsFixed(2)}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
            fontSize: 16,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
