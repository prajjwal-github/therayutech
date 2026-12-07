import 'dart:typed_data';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_html_to_pdf_plus/flutter_html_to_pdf_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

/// Native report output: render the report HTML with the platform's own
/// HTML→PDF renderer, then hand the bytes to the system save / print dialog.
///
/// Its twin, `report_output_web.dart`, exists because every plugin used here —
/// path_provider, flutter_html_to_pdf_plus, flutter_file_dialog — is mobile
/// only. On the web build this whole chain threw, so every "Download as PDF"
/// button failed with the generic "Could not generate PDF" message. There, the
/// browser's own print pipeline produces the document instead.
///
/// Both sides expose the same three functions, so `ReportPdfService` never has
/// to know which platform it is on.

/// Renders [html] to PDF bytes (A4).
Future<Uint8List> renderPdf(String html, {String name = 'report'}) async {
  final dir = await getTemporaryDirectory();
  return FlutterHtmlToPdf.convertFromHtmlContentBytes(
    content: html,
    configuration: PrintPdfConfiguration(
      targetDirectory: dir.path,
      targetName: name,
      margins: const PdfPageMargin(top: 0, bottom: 0, left: 0, right: 0),
    ),
  );
}

/// Renders [html] and offers it to the user to save. The system "Save to…"
/// dialog defaults to Downloads. Returns the saved path, or null if cancelled.
Future<String?> saveReport(String html, String filename) async {
  final bytes = await renderPdf(html, name: filename.replaceAll('.pdf', ''));
  return FlutterFileDialog.saveFile(
    params: SaveFileDialogParams(
      data: bytes,
      fileName: filename,
      mimeTypesFilter: const ['application/pdf'],
    ),
  );
}

/// Opens the print preview for [html] (which also offers Save as PDF).
Future<void> printReport(String html) async {
  final bytes = await renderPdf(html);
  await Printing.layoutPdf(onLayout: (_) => bytes);
}
