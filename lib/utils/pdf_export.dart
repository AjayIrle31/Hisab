import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sheet_model.dart';
import '../utils/formula_engine.dart';

class PdfExport {
  static Future<Uint8List> generateSheetPdf(SheetModel sheet) async {
    final doc = pw.Document();

    final headers = sheet.columns.map((c) => c.title).toList();
    final data = <List<String>>[];
    for (var rIdx = 0; rIdx < sheet.rows.length; rIdx++) {
      final row = sheet.rows[rIdx];
      final rowData = <String>[];
      for (var cIdx = 0; cIdx < sheet.columns.length; cIdx++) {
        final c = sheet.columns[cIdx];
        final cell = row.values[c.key];
        if (cell == null) {
          rowData.add('');
          continue;
        }
        if (cell.formula != null && cell.formula!.startsWith('=')) {
          final v = FormulaEngine.evaluateCellFormula(
              sheet, rIdx, cIdx, cell.formula!);
          rowData.add(v.toString());
        } else {
          rowData.add(cell.value?.toString() ?? '');
        }
      }
      data.add(rowData);
    }

    doc.addPage(pw.MultiPage(build: (ctx) {
      return [
        pw.Header(
            level: 0,
            child:
                pw.Text(sheet.name, style: const pw.TextStyle(fontSize: 20))),
        pw.SizedBox(height: 8),
        pw.Table.fromTextArray(headers: headers, data: data),
      ];
    }));

    return doc.save();
  }

  static Future<void> sharePdf(Uint8List bytes, String filename) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}
