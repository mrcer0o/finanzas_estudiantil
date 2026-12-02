import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'report_repository.dart';

String _escape(String v) {
  final needsQuotes =
      v.contains(';') || v.contains('"') || v.contains('\n') || v.contains('\r');
  return needsQuotes ? '"${v.replaceAll('"', '""')}"' : v;
}

/// CSV con separador ; (Excel en español).
String buildCsv(List<ExportRow> rows) {
  final df = DateFormat('dd/MM/yyyy');
  final lines = <String>['Fecha;Tipo;Categoría;Monto;Nota'];
  for (final r in rows) {
    lines.add([
      df.format(r.date),
      r.type,
      r.category,
      r.amount.toString(),
      r.note ?? '',
    ].map(_escape).join(';'));
  }
  return lines.join('\r\n');
}

class CsvExportService {
  CsvExportService(this._repo);

  final ReportRepository _repo;

  Future<void> shareMonth(DateTime month) async {
    final rows = await _repo.monthRows(month);
    // BOM UTF-8 para que Excel muestre bien las tildes.
    final bytes = <int>[0xEF, 0xBB, 0xBF, ...utf8.encode(buildCsv(rows))];

    final dir = await getTemporaryDirectory();
    final name = 'FinanzasEstudiantil_${DateFormat('yyyyMM').format(month)}.csv';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'text/csv')], subject: name),
    );
  }
}