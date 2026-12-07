import 'package:flutter/foundation.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PrescriptionPdfService {
  /// The default PDF font (Helvetica) has no glyphs for en/em dashes, bullets
  /// or arrows, so they render as tofu (a crossed box). Map them to ASCII.
  static String _ascii(String? s) {
    if (s == null) return '';
    return s
        .replaceAll('–', '-') // – en dash
        .replaceAll('—', '-') // — em dash
        .replaceAll('•', '-') // • bullet
        .replaceAll('·', '-') // · middle dot
        .replaceAll('→', '->') // → arrow
        .replaceAll('‘', "'")
        .replaceAll('’', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"');
  }

  /// Generate and share a PDF prescription from a list of pill maps.
  /// Each map has keys: title, subtitle, time, status.
  static Future<void> downloadPrescriptions(
    List<Map<String, String>> pills,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 16),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: PdfColors.grey300),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Therayu Health',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal700,
                      ),
                    ),
                    pw.Text(
                      'Prescription Summary',
                      style: const pw.TextStyle(
                          fontSize: 12, color: PdfColors.grey600),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      DateFormat('dd MMM yyyy').format(DateTime.now()),
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                    pw.Text(
                      '${pills.length} medication(s)',
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Table header
          pw.Container(
            color: PdfColors.teal50,
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: pw.Row(
              children: [
                pw.Expanded(
                    flex: 3,
                    child: pw.Text('Medicine',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
                pw.Expanded(
                    flex: 2,
                    child: pw.Text('Frequency',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
                pw.Expanded(
                    flex: 2,
                    child: pw.Text('Duration',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
                pw.Expanded(
                    flex: 1,
                    child: pw.Text('Status',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
              ],
            ),
          ),

          // Rows
          ...pills.asMap().entries.map((entry) {
            final i = entry.key;
            final p = entry.value;
            return pw.Container(
              color: i.isEven ? PdfColors.white : PdfColors.grey50,
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(_ascii(p['title']),
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(_ascii(p['subtitle']),
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(_ascii(p['time']),
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(_ascii(p['status']),
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
                ],
              ),
            );
          }),

          pw.SizedBox(height: 24),
          pw.Text(
            'This prescription summary was generated by Therayu. '
            'Please consult your doctor before making any changes to your medication.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    try {
      // Download (save to device) rather than open the share sheet.
      await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: await pdf.save(),
          fileName:
              'Therayu_Prescriptions_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
          mimeTypesFilter: const ['application/pdf'],
        ),
      );
    } catch (e) {
      debugPrint('PrescriptionPdfService: failed to save PDF: $e');
    }
  }
}
