import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:http/http.dart' as http;

/// Downloads a remote file (e.g. a presigned report URL) and hands it to the
/// system "Save to…" dialog so the patient/doctor can keep it on-device.
class FileDownloadService {
  /// Fetches [url] and opens the save dialog. Returns the saved path, or null
  /// if the user cancelled. Throws on a network/HTTP failure.
  static Future<String?> download(String url, {String? suggestedName}) async {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Download failed (${res.statusCode})');
    }
    final mime = res.headers['content-type']?.split(';').first.trim();
    final name = _fileName(url, suggestedName, mime);
    return FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        data: res.bodyBytes,
        fileName: name,
        mimeTypesFilter: mime != null && mime.isNotEmpty ? [mime] : null,
      ),
    );
  }

  /// Build a sensible download filename with an extension the OS understands.
  static String _fileName(String url, String? suggested, String? mime) {
    String base = (suggested != null && suggested.trim().isNotEmpty)
        ? suggested.trim()
        : _lastPathSegment(url) ?? 'report';
    base = base.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (_hasExtension(base)) return base;
    final ext = _extForMime(mime) ?? _extFromUrl(url) ?? '';
    return ext.isEmpty ? base : '$base.$ext';
  }

  static String? _lastPathSegment(String url) {
    try {
      final seg = Uri.parse(url).path.split('/').where((s) => s.isNotEmpty);
      return seg.isEmpty ? null : seg.last;
    } catch (_) {
      return null;
    }
  }

  static bool _hasExtension(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 && dot >= name.length - 6; // e.g. ".pdf", ".jpeg"
  }

  static String? _extFromUrl(String url) {
    final seg = _lastPathSegment(url);
    if (seg == null) return null;
    final dot = seg.lastIndexOf('.');
    return (dot > 0 && dot < seg.length - 1) ? seg.substring(dot + 1) : null;
  }

  static String? _extForMime(String? mime) {
    switch (mime) {
      case 'application/pdf':
        return 'pdf';
      case 'image/jpeg':
        return 'jpg';
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      case 'image/heic':
        return 'heic';
      default:
        return null;
    }
  }
}
