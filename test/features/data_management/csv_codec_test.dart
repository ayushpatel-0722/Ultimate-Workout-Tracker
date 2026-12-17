import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/features/data_management/services/csv_codec.dart';

void main() {
  test('BackupCsvCodec round-trips commas, quotes, newlines, NULLs, decimals, epoch ms, and unicode', () {
    const headers = ['id', 'name', 'notes', 'weight', 'created_at'];
    final rows = <Map<String, Object?>>[
      {
        'id': '1',
        'name': 'Bench "Flat", Press',
        'notes': 'Line 1\nLine 2 · 💪',
        'weight': 42.5,
        'created_at': 1766048400000,
      },
      {
        'id': '2',
        'name': 'Squat',
        'notes': null,
        'weight': 100.0,
        'created_at': 1766048400123,
      },
    ];

    final bytes = BackupCsvCodec.encodeRows(headers: headers, rows: rows);
    final decoded = BackupCsvCodec.decodeBytes(bytes);

    expect(decoded.headers, headers);
    expect(decoded.rows.length, 2);
    expect(decoded.rows[0]['name'], 'Bench "Flat", Press');
    expect(decoded.rows[0]['notes'], 'Line 1\nLine 2 · 💪');
    expect(decoded.rows[0]['weight'], '42.5');
    expect(decoded.rows[0]['created_at'], '1766048400000');
    expect(decoded.rows[1]['notes'], '');
  });
}
