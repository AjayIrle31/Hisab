import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sheet_controller.dart';
import '../models/sheet_model.dart';
import '../models/entry_model.dart';
import '../models/cell.dart';
import '../utils/pdf_export.dart';
import '../widgets/total_row.dart';

class SheetScreen extends StatefulWidget {
  final String sheetId;
  const SheetScreen({super.key, required this.sheetId});

  @override
  State<SheetScreen> createState() => _SheetScreenState();
}

class _SheetScreenState extends State<SheetScreen> {
  late SheetController ctrl;
  SheetModel? sheet;

  @override
  void initState() {
    super.initState();
    ctrl = Get.find<SheetController>();
    sheet = ctrl.sheets.firstWhere((s) => s.id == widget.sheetId,
        orElse: () => SheetModel(id: widget.sheetId, name: 'Untitled'));
  }

  void save() async {
    if (sheet == null) return;
    await ctrl.saveSheet(sheet!);
    setState(() {});
  }

  Future<void> _showAddColumnDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    DataType dtype = DataType.text;
    ColumnCalculation calc = ColumnCalculation.none;
    final formulaCtrl = TextEditingController();

    final res = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
              return AlertDialog(
                title: const Text('Add column'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: titleCtrl,
                      decoration:
                          const InputDecoration(hintText: 'Column title')),
                  const SizedBox(height: 8),
                  DropdownButton<DataType>(
                      value: dtype,
                      items: DataType.values
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d.name)))
                          .toList(),
                      onChanged: (v) =>
                          setSt(() => dtype = v ?? DataType.text)),
                  const SizedBox(height: 8),
                  DropdownButton<ColumnCalculation>(
                      value: calc,
                      items: ColumnCalculation.values
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d.name)))
                          .toList(),
                      onChanged: (v) =>
                          setSt(() => calc = v ?? ColumnCalculation.none)),
                  if (calc == ColumnCalculation.custom)
                    TextField(
                        controller: formulaCtrl,
                        decoration: const InputDecoration(
                            hintText: 'Formula (e.g. c0 + c1 / c2)'))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        Navigator.pop(ctx, true);
                      },
                      child: const Text('Add'))
                ],
              );
            }));

    if (res == true) {
      final key =
          'c${sheet!.columns.length}_${DateTime.now().millisecondsSinceEpoch}';
      final col = SheetColumn(
        key: key,
        title: titleCtrl.text.trim(),
        isNumeric: dtype == DataType.number,
        dataType: dtype,
        calculation: calc,
        formula:
            formulaCtrl.text.trim().isEmpty ? null : formulaCtrl.text.trim(),
      );
      sheet!.columns.add(col);
      for (var r in sheet!.rows) {
        if (col.dataType == DataType.number) {
          r.values[key] = Cell(value: 0);
        } else if (col.dataType == DataType.date) {
          r.values[key] = Cell(value: DateTime.now().toIso8601String());
        } else {
          r.values[key] = Cell(value: '');
        }
      }
      setState(() {});
    }
  }

  Future<void> _showEditColumnDialog(
      BuildContext context, SheetColumn col) async {
    final titleCtrl = TextEditingController(text: col.title);
    DataType dtype = col.dataType;
    ColumnCalculation calc = col.calculation;
    final formulaCtrl = TextEditingController(text: col.formula ?? '');

    final res = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
              return AlertDialog(
                title: const Text('Edit column'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: titleCtrl,
                      decoration:
                          const InputDecoration(hintText: 'Column title')),
                  const SizedBox(height: 8),
                  DropdownButton<DataType>(
                      value: dtype,
                      items: DataType.values
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d.name)))
                          .toList(),
                      onChanged: (v) =>
                          setSt(() => dtype = v ?? DataType.text)),
                  const SizedBox(height: 8),
                  DropdownButton<ColumnCalculation>(
                      value: calc,
                      items: ColumnCalculation.values
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d.name)))
                          .toList(),
                      onChanged: (v) =>
                          setSt(() => calc = v ?? ColumnCalculation.none)),
                  if (calc == ColumnCalculation.custom)
                    TextField(
                        controller: formulaCtrl,
                        decoration: const InputDecoration(
                            hintText: 'Formula (e.g. c0 + c1 / c2)'))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) return;
                        Navigator.pop(ctx, true);
                      },
                      child: const Text('Save'))
                ],
              );
            }));

    if (res == true) {
      col.title = titleCtrl.text.trim();
      col.dataType = dtype;
      col.isNumeric = dtype == DataType.number;
      col.calculation = calc;
      col.formula =
          formulaCtrl.text.trim().isEmpty ? null : formulaCtrl.text.trim();
      // optionally, normalize existing values for data type changes (keep simple)
      for (var r in sheet!.rows) {
        final v = r.values[col.key];
        if (col.dataType == DataType.number) {
          if (v is Cell) {
            final raw = v.value;
            r.values[col.key] = Cell(
                value: raw is num
                    ? raw
                    : (raw is String ? (num.tryParse(raw) ?? 0) : 0));
          } else {
            r.values[col.key] = Cell(value: 0);
          }
        } else if (col.dataType == DataType.date) {
          r.values[col.key] = Cell(
              value: v is Cell
                  ? (v.value?.toString() ?? DateTime.now().toIso8601String())
                  : DateTime.now().toIso8601String());
        } else {
          r.values[col.key] =
              Cell(value: v is Cell ? (v.value?.toString() ?? '') : '');
        }
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (sheet == null) {
      return const Scaffold(body: Center(child: Text('Sheet not found')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(sheet!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final bytes = await PdfExport.generateSheetPdf(sheet!);
              await PdfExport.sharePdf(bytes, '${sheet!.name}.pdf');
            },
          ),
          IconButton(icon: const Icon(Icons.save), onPressed: save),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 600),
                child: sheet!.columns.isEmpty
                    ? SizedBox(
                        width: 600,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                  'No columns yet. Add a column to start the sheet.'),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.view_column),
                                label: const Text('Add column'),
                                onPressed: () async {
                                  await _showAddColumnDialog(context);
                                },
                              )
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Table(
                          border: TableBorder.all(color: Colors.grey.shade300),
                          defaultColumnWidth: const FixedColumnWidth(180),
                          children: [
                            // header row
                            TableRow(
                              decoration:
                                  BoxDecoration(color: Colors.grey[100]),
                              children: sheet!.columns
                                  .map((c) => Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Row(
                                          children: [
                                            Expanded(child: Text(c.title)),
                                            IconButton(
                                                icon: const Icon(Icons.edit,
                                                    size: 16),
                                                onPressed: () async {
                                                  await _showEditColumnDialog(
                                                      context, c);
                                                  setState(() {});
                                                })
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                            // data rows
                            ...List<TableRow>.generate(sheet!.rows.length,
                                (rIdx) {
                              final row = sheet!.rows[rIdx];
                              return TableRow(
                                  children: sheet!.columns.map((col) {
                                final key = col.key;
                                final cell = row.values[key];
                                Widget child;
                                if (col.dataType == DataType.image) {
                                  child = InkWell(
                                    onTap: () {
                                      // image picker integration could go here
                                    },
                                    child: Container(
                                      height: 48,
                                      alignment: Alignment.centerLeft,
                                      child: Text(cell?.value?.toString() ??
                                          'Tap to add image'),
                                    ),
                                  );
                                } else {
                                  final display = cell?.formula ??
                                      cell?.value?.toString() ??
                                      '';
                                  child = TextFormField(
                                    initialValue: display,
                                    decoration: const InputDecoration(
                                        border: InputBorder.none),
                                    keyboardType: col.dataType ==
                                            DataType.number
                                        ? const TextInputType.numberWithOptions(
                                            decimal: true)
                                        : (col.dataType == DataType.date
                                            ? TextInputType.datetime
                                            : TextInputType.text),
                                    onChanged: (v) {
                                      if (v.startsWith('=')) {
                                        row.values[key] =
                                            Cell(formula: v, value: null);
                                      } else if (col.dataType ==
                                          DataType.number) {
                                        row.values[key] = Cell(
                                            value: double.tryParse(v) ?? 0);
                                      } else if (col.dataType ==
                                          DataType.date) {
                                        row.values[key] = Cell(value: v);
                                      } else {
                                        row.values[key] = Cell(value: v);
                                      }
                                    },
                                  );
                                }
                                return Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(height: 48, child: child));
                              }).toList());
                            })
                          ],
                        ),
                      ),
              ),
            ),
          ),
          TotalRow(sheet: sheet!),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(spacing: 8, children: [
              ElevatedButton.icon(
                  onPressed: () {
                    // add row
                    final newRow = EntryModel(values: {});
                    for (var c in sheet!.columns) {
                      if (c.dataType == DataType.number) {
                        newRow.values[c.key] = Cell(value: 0);
                      } else if (c.dataType == DataType.date) {
                        newRow.values[c.key] =
                            Cell(value: DateTime.now().toIso8601String());
                      } else {
                        newRow.values[c.key] = Cell(value: '');
                      }
                    }
                    setState(() => sheet!.rows.add(newRow));
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add row')),
              ElevatedButton.icon(
                  onPressed: () async {
                    await _showAddColumnDialog(context);
                  },
                  icon: const Icon(Icons.view_column),
                  label: const Text('Add column')),
              ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      sheet!.rows.clear();
                    });
                  },
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear rows')),
            ]),
          )
        ],
      ),
    );
  }
}
