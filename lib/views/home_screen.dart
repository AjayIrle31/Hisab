import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sheet_controller.dart';
import 'sheet_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SheetController ctrl = Get.put(SheetController());

    return Scaffold(
      appBar: AppBar(title: const Text('Hisaab')),
      body: Obx(() {
        final sheets = ctrl.sheets;
        if (sheets.isEmpty) {
          return const Center(child: Text('No sheets yet. Tap + to add.'));
        }
        return ListView.builder(
          itemCount: sheets.length,
          itemBuilder: (context, i) {
            final s = sheets[i];
            return ListTile(
              title: Text(s.name),
              subtitle: Text('Updated: ${s.updatedAt.toLocal()}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => ctrl.deleteSheet(s.id),
              ),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SheetScreen(sheetId: s.id))),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final nameCtrl = TextEditingController();
          final res = await showDialog<String?>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Create sheet'),
              content: TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(hintText: 'Sheet name')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, nameCtrl.text.trim()),
                    child: const Text('Create')),
              ],
            ),
          );
          if (res != null && res.isNotEmpty) {
            await ctrl.createSheet(res);
          }
        },
      ),
    );
  }
}
