import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';

/// UTF-8 (with BOM) CSV encoder/decoder preserving NULLs as empty cells,
/// exact numbers/epoch ms, and escaping commas, quotes, and newlines.
abstract final class BackupCsvCodec {
  static const String _bom = '\uFEFF';
  static final Csv _codec = Csv();

  static Uint8List encodeRows({
    required List<String> headers,
    required List<Map<String, Object?>> rows,
  }) {
    final matrix = <List<dynamic>>[
      headers,
      for (final row in rows) [for (final h in headers) row[h] ?? ''],
    ];
    final csvString = '$_bom${_codec.encode(matrix)}';
    return Uint8List.fromList(utf8.encode(csvString));
  }

  static ({List<String> headers, List<Map<String, String>> rows}) decodeBytes(
    Uint8List bytes,
  ) {
    var content = utf8.decode(bytes);
    if (content.startsWith(_bom)) {
      content = content.substring(1);
    }
    if (content.trim().isEmpty) {
      return (headers: const [], rows: const []);
    }

    final table = _codec.decode(content);
    if (table.isEmpty) {
      return (headers: const [], rows: const []);
    }

    final headers = table.first.map((e) => e.toString().trim()).toList();
    final parsedRows = <Map<String, String>>[];
    for (var i = 1; i < table.length; i++) {
      final rawRow = table[i];
      if (rawRow.length == 1 && rawRow.first.toString().isEmpty) continue;
      final map = <String, String>{};
      for (var c = 0; c < headers.length; c++) {
        map[headers[c]] = c < rawRow.length ? rawRow[c].toString() : '';
      }
      parsedRows.add(map);
    }

    return (headers: headers, rows: parsedRows);
  }
}
