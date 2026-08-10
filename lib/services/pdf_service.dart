import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

Future<String> generatePdf(String userName, List<Map<String, dynamic>> punches) async {
  final doc = pw.Document();
  final df = DateFormat('yyyy-MM-dd HH:mm:ss');

  doc.addPage(pw.Page(build: (pw.Context ctx) {
    return pw.Column(children: [
      pw.Text('Relatório de Ponto - $userName', style: pw.TextStyle(fontSize: 18)),
      pw.SizedBox(height: 12),
      pw.Table.fromTextArray(
          headers: ['Tipo', 'Timestamp'],
          data: punches.map((p) => [p['type'], df.format(DateTime.fromMillisecondsSinceEpoch(p['ts']))]).toList())
    ]);
  }));

  final output = await getTemporaryDirectory();
  final file = File('${output.path}/ponto_${DateTime.now().millisecondsSinceEpoch}.pdf');
  await file.writeAsBytes(await doc.save());
  return file.path;
}
