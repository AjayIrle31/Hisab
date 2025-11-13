import '../models/sheet_model.dart';
import '../models/cell.dart';

class FormulaEngine {
  // Convert column letters (A, B, ..., Z, AA, AB) to zero-based index
  static int columnLettersToIndex(String letters) {
    var s = letters.toUpperCase();
    int result = 0;
    for (var i = 0; i < s.length; i++) {
      result = result * 26 + (s.codeUnitAt(i) - 'A'.codeUnitAt(0) + 1);
    }
    return result - 1;
  }

  // Parse a cell reference like A1 -> (colIndex, rowIndexZeroBased)
  static Map<String, int>? parseCellRef(String ref) {
    final m = RegExp(r'^([A-Za-z]+)(\d+)$').firstMatch(ref);
    if (m == null) return null;
    final col = m.group(1)!;
    final row = int.tryParse(m.group(2)!) ?? 0;
    return {'col': columnLettersToIndex(col), 'row': row - 1};
  }

  // Evaluate a formula string for a specific cell (rowIndex, colIndex)
  // Uses memoization map to avoid repeated evaluation and detect cycles.
  static double evaluateCellFormula(
      SheetModel sheet, int targetRow, int targetCol, String formula,
      {Map<String, double> memo = const {}, Set<String> visiting = const {}}) {
    memo =
        Map<String, double>.from(memo); // Create mutable copy of default value
    visiting =
        Set<String>.from(visiting); // Create mutable copy of default value
    final key = '${targetCol}_$targetRow';
    if (memo.containsKey(key)) return memo[key]!;
    if (visiting.contains(key)) return 0; // cycle -> treat as 0 to avoid crash
    visiting.add(key);

    String expr = formula.trim();
    if (expr.startsWith('=')) expr = expr.substring(1);

    // Handle functions SUM(...) and AVG(...), MIN, MAX
    expr = _expandFunctions(expr, sheet, memo, visiting);

    // Replace cell refs like A1 with numeric literals
    expr = expr.replaceAllMapped(RegExp(r'([A-Za-z]+\d+)'), (m) {
      final ref = m.group(1)!;
      final loc = _parseCellRefFlexible(ref);
      if (loc == null) return '0';
      final colIdx = loc['col']!;
      final rowIdx = loc['row']!;
      if (colIdx < 0 || colIdx >= sheet.columns.length) return '0';
      if (rowIdx < 0 || rowIdx >= sheet.rows.length) return '0';
      final cell = sheet.rows[rowIdx].values[sheet.columns[colIdx].key];
      if (cell == null) return '0';
      if (cell.formula != null && cell.formula!.startsWith('=')) {
        final val = evaluateCellFormula(sheet, rowIdx, colIdx, cell.formula!,
            memo: memo, visiting: visiting);
        memo['${colIdx}_$rowIdx'] = val;
        return val.toString();
      }
      final v = cell.value;
      if (v is num) return v.toString();
      final parsed = double.tryParse(v?.toString() ?? '');
      return (parsed ?? 0).toString();
    });

    // Now evaluate arithmetic expression
    final value = _evaluateArithmetic(expr);
    memo[key] = value;
    visiting.remove(key);
    return value;
  }

  static String _expandFunctions(String expr, SheetModel sheet,
      Map<String, double> memo, Set<String> visiting) {
    // Handle SUM, AVG, MIN, MAX with ranges or comma-separated args
    expr = expr.replaceAllMapped(RegExp(r'(?i)SUM\(([^)]+)\)'), (m) {
      final inner = m.group(1)!;
      final values = _collectValuesFromArg(inner, sheet, memo, visiting);
      final res = values.fold<double>(0.0, (p, e) => p + e);
      return res.toString();
    });
    expr = expr.replaceAllMapped(RegExp(r'(?i)AVG\(([^)]+)\)'), (m) {
      final inner = m.group(1)!;
      final values = _collectValuesFromArg(inner, sheet, memo, visiting);
      if (values.isEmpty) return '0';
      final res = values.fold<double>(0.0, (p, e) => p + e) / values.length;
      return res.toString();
    });
    expr = expr.replaceAllMapped(RegExp(r'(?i)MIN\(([^)]+)\)'), (m) {
      final inner = m.group(1)!;
      final values = _collectValuesFromArg(inner, sheet, memo, visiting);
      if (values.isEmpty) return '0';
      final res = values.reduce((a, b) => a < b ? a : b);
      return res.toString();
    });
    expr = expr.replaceAllMapped(RegExp(r'(?i)MAX\(([^)]+)\)'), (m) {
      final inner = m.group(1)!;
      final values = _collectValuesFromArg(inner, sheet, memo, visiting);
      if (values.isEmpty) return '0';
      final res = values.reduce((a, b) => a > b ? a : b);
      return res.toString();
    });
    return expr;
  }

  static List<double> _collectValuesFromArg(String arg, SheetModel sheet,
      Map<String, double> memo, Set<String> visiting) {
    final parts = arg.split(',');
    final out = <double>[];
    for (var p in parts) {
      p = p.trim();
      if (p.contains(':')) {
        // range
        final bounds = p.split(':').map((s) => s.trim()).toList();
        if (bounds.length == 2) {
          final start = _parseCellRefFlexible(bounds[0]);
          final end = _parseCellRefFlexible(bounds[1]);
          if (start == null || end == null) continue;
          final startCol = start['col']!;
          final startRow = start['row']!;
          final endCol = end['col']!;
          final endRow = end['row']!;
          final colStart = startCol <= endCol ? startCol : endCol;
          final colEnd = startCol <= endCol ? endCol : startCol;
          final rowStart = startRow <= endRow ? startRow : endRow;
          final rowEnd = startRow <= endRow ? endRow : startRow;
          for (var ci = colStart; ci <= colEnd; ci++) {
            if (ci < 0 || ci >= sheet.columns.length) continue;
            for (var ri = rowStart; ri <= rowEnd; ri++) {
              if (ri < 0 || ri >= sheet.rows.length) continue;
              final cell = sheet.rows[ri].values[sheet.columns[ci].key];
              final v = _cellToNum(cell, sheet, ri, ci, memo, visiting);
              out.add(v);
            }
          }
        }
      } else if (RegExp(r'^[A-Za-z]+\d+$').hasMatch(p)) {
        final loc = _parseCellRefFlexible(p);
        if (loc == null) continue;
        final colIdx = loc['col']!;
        final rowIdx = loc['row']!;
        if (colIdx < 0 || colIdx >= sheet.columns.length) continue;
        if (rowIdx < 0 || rowIdx >= sheet.rows.length) continue;
        final cell = sheet.rows[rowIdx].values[sheet.columns[colIdx].key];
        final v = _cellToNum(cell, sheet, rowIdx, colIdx, memo, visiting);
        out.add(v);
      } else {
        final n = double.tryParse(p) ?? 0.0;
        out.add(n);
      }
    }
    return out;
  }

  static double _cellToNum(Cell? cell, SheetModel sheet, int rowIdx, int colIdx,
      Map<String, double> memo, Set<String> visiting) {
    if (cell == null) return 0.0;
    if (cell.formula != null && cell.formula!.startsWith('=')) {
      return evaluateCellFormula(sheet, rowIdx, colIdx, cell.formula!,
          memo: memo, visiting: visiting);
    }
    final v = cell.value;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0.0;
  }

  static Map<String, int>? _parseCellRefFlexible(String token) {
    final m = RegExp(r'^([A-Za-z]+)(\d+)$').firstMatch(token);
    if (m == null) return null;
    final col = m.group(1)!;
    final row = int.tryParse(m.group(2)!) ?? 0;
    return {'col': columnLettersToIndex(col), 'row': row - 1};
  }

  // Basic arithmetic evaluator with + - * / and parentheses
  static double _evaluateArithmetic(String expr) {
    final tokens = <String>[];
    final re = RegExp(r"(\d+\.?\d*|[+\-*/()])");
    for (final m in re.allMatches(expr)) tokens.add(m.group(0)!);

    // Shunting-yard to RPN
    final out = <String>[];
    final ops = <String>[];
    int prec(String op) {
      if (op == '+' || op == '-') return 1;
      if (op == '*' || op == '/') return 2;
      return 0;
    }

    bool isOperator(String t) => ['+', '-', '*', '/'].contains(t);
    for (final t in tokens) {
      if (RegExp(r'^\d').hasMatch(t)) {
        out.add(t);
      } else if (isOperator(t)) {
        while (ops.isNotEmpty &&
            isOperator(ops.last) &&
            prec(ops.last) >= prec(t)) {
          out.add(ops.removeLast());
        }
        ops.add(t);
      } else if (t == '(') {
        ops.add(t);
      } else if (t == ')') {
        while (ops.isNotEmpty && ops.last != '(') out.add(ops.removeLast());
        if (ops.isNotEmpty && ops.last == '(') ops.removeLast();
      }
    }
    while (ops.isNotEmpty) out.add(ops.removeLast());

    // evaluate RPN
    final stack = <double>[];
    for (final t in out) {
      if (isOperator(t)) {
        if (stack.length < 2) return 0;
        final b = stack.removeLast();
        final a = stack.removeLast();
        double res = 0;
        switch (t) {
          case '+':
            res = a + b;
            break;
          case '-':
            res = a - b;
            break;
          case '*':
            res = a * b;
            break;
          case '/':
            res = b == 0 ? 0 : a / b;
            break;
        }
        stack.add(res);
      } else {
        stack.add(double.tryParse(t) ?? 0.0);
      }
    }
    return stack.isNotEmpty ? stack.last : 0.0;
  }
}
