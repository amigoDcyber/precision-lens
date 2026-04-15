import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/scan_model.dart';

class ExportHelper {
  static Future<void> exportAsCSV(List<ScanModel> scans) async {
    final List<String> lines = ['id,content,type,scan_type,timestamp,notes'];

    for (final scan in scans) {
      final escapedContent = scan.content.replaceAll('"', '""');
      lines.add(
          '${scan.id},"$escapedContent",${scan.type},${scan.scanType},${scan.timestamp},${scan.notes ?? ""}');
    }

    final String csv = lines.join('\n');
    final Directory dir = await getApplicationDocumentsDirectory();
    final String fileName =
        'precision_lens_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final File file = File('${dir.path}/$fileName');

    await file.writeAsString(csv);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Precision Lens scan history export',
    );
  }

  static Future<void> exportAsJSON(List<ScanModel> scans) async {
    final List<Map<String, dynamic>> data =
        scans.map((s) => s.toMap()).toList();
    final String json = _encodeJson(data);

    final Directory dir = await getApplicationDocumentsDirectory();
    final String fileName =
        'precision_lens_export_${DateTime.now().millisecondsSinceEpoch}.json';
    final File file = File('${dir.path}/$fileName');

    await file.writeAsString(json);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Precision Lens scan history export',
    );
  }

  static String _encodeJson(List<Map<String, dynamic>> data) {
    final StringBuffer buffer = StringBuffer();
    buffer.write('[');
    for (int i = 0; i < data.length; i++) {
      if (i > 0) buffer.write(',');
      buffer.write(_mapToJson(data[i]));
    }
    buffer.write(']');
    return buffer.toString();
  }

  static String _mapToJson(Map<String, dynamic> map) {
    final List<String> entries = [];
    map.forEach((key, value) {
      entries.add('"$key":${_valueToJson(value)}');
    });
    return '{${entries.join(',')}}';
  }

  static String _valueToJson(dynamic value) {
    if (value == null) return 'null';
    if (value is String) return '"${_escapeString(value)}"';
    if (value is num) return value.toString();
    if (value is bool) return value.toString();
    return '"$value"';
  }

  static String _escapeString(String s) {
    return s
        .replaceAll('\\', '\\\\')
        .replaceAll('"', '\\"')
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\r')
        .replaceAll('\t', '\\t');
  }
}
