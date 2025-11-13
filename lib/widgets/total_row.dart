import 'package:flutter/material.dart';
import '../models/sheet_model.dart';
import '../utils/formula_engine.dart';

class TotalRow extends StatelessWidget {
  final SheetModel sheet;
  const TotalRow({super.key, required this.sheet});

  Map<String, num> _computeTotals() {
    final totals = <String, num>{};
    final memo = <String, double>{};
    for (var colIndex = 0; colIndex < sheet.columns.length; colIndex++) {
      final c = sheet.columns[colIndex];
      double t = 0;
      if (c.calculation == ColumnCalculation.none &&
          c.dataType != DataType.number) {
        continue;
      }
      if (c.calculation == ColumnCalculation.sum ||
          c.dataType == DataType.number) {
        for (var rIdx = 0; rIdx < sheet.rows.length; rIdx++) {
          final cell = sheet.rows[rIdx].values[c.key];
          if (cell == null) continue;
          if (cell.formula != null && cell.formula!.startsWith('=')) {
            final v = FormulaEngine.evaluateCellFormula(
                sheet, rIdx, colIndex, cell.formula!,
                memo: memo, visiting: <String>{});
            t += v;
          } else {
            final val = cell.value;
            if (val is num) {
              t += val;
            } else {
              t += double.tryParse(val?.toString() ?? '') ?? 0;
            }
          }
        }
      } else if (c.calculation == ColumnCalculation.avg) {
        var count = 0;
        for (var rIdx = 0; rIdx < sheet.rows.length; rIdx++) {
          final cell = sheet.rows[rIdx].values[c.key];
          if (cell == null) continue;
          if (cell.formula != null && cell.formula!.startsWith('=')) {
            final v = FormulaEngine.evaluateCellFormula(
                sheet, rIdx, colIndex, cell.formula!,
                memo: memo, visiting: <String>{});
            t += v;
            count++;
          } else {
            final val = cell.value;
            if (val is num) {
              t += val;
              count++;
            } else {
              final n = double.tryParse(val?.toString() ?? '');
              if (n != null) {
                t += n;
                count++;
              }
            }
          }
        }
        if (count > 0) t = t / count;
      } else if (c.calculation == ColumnCalculation.custom &&
          (c.formula?.isNotEmpty ?? false)) {
        for (var rIdx = 0; rIdx < sheet.rows.length; rIdx++) {
          final v = FormulaEngine.evaluateCellFormula(
              sheet, rIdx, colIndex, c.formula!,
              memo: memo, visiting: <String>{});
          t += v;
        }
      }
      totals[c.key] = t;
    }
    return totals;
  }

  @override
  Widget build(BuildContext context) {
    final totals = _computeTotals();
    if (totals.isEmpty) return const SizedBox.shrink();
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: sheet.columns.map((c) {
          if (!c.isNumeric) return const Expanded(child: Text(''));
          final val = totals[c.key] ?? 0;
          return Expanded(
              child: Text('Total ${c.title}: $val',
                  style: const TextStyle(fontWeight: FontWeight.bold)));
        }).toList(),
      ),
    );
  }
}
