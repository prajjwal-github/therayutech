import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// A file the user chose, in whatever form the platform can hand it over.
///
/// On Android/iOS/desktop a picked file has a real filesystem [path] and an
/// upload streams straight from disk. The web has no filesystem path — the
/// browser only gives us the [bytes] — so `PlatformFile.path` is always null
/// there, and upload code that reads it silently does nothing. That is why
/// document sharing and report uploads worked on Android only.
///
/// Carrying both lets [toMultipartFile] stream from disk where it can and fall
/// back to the in-memory bytes on the web.
@immutable
class PickedUpload {
  const PickedUpload({required this.name, this.path, this.bytes})
      : assert(
          path != null || bytes != null,
          'a PickedUpload needs either a path or its bytes',
        );

  /// File name including its extension — the only handle the web gives us, and
  /// what the backend stores as the document name.
  final String name;

  /// Filesystem path. Null on the web.
  final String? path;

  /// File contents. Populated on the web, null elsewhere.
  final Uint8List? bytes;

  /// Wraps an [XFile] from `image_picker`.
  ///
  /// Reads the bytes on the web, where an XFile's `path` is a `blob:` URL that
  /// `dart:io` cannot open.
  static Future<PickedUpload> fromXFile(XFile file) async {
    if (kIsWeb) {
      return PickedUpload(name: file.name, bytes: await file.readAsBytes());
    }
    return PickedUpload(name: file.name, path: file.path);
  }

  /// Builds the multipart part for [field], streaming from disk when there is a
  /// path and using the in-memory bytes otherwise.
  Future<http.MultipartFile> toMultipartFile(String field) async {
    final String? filePath = path;
    if (filePath != null) {
      return http.MultipartFile.fromPath(field, filePath);
    }
    return http.MultipartFile.fromBytes(field, bytes!, filename: name);
  }
}

/// Opens the platform file picker for a single file, on every platform
/// including the web. Returns null when the user cancels or the pick yields
/// nothing usable.
Future<PickedUpload?> pickSingleFile({List<String>? allowedExtensions}) async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles(
    // Pull the contents into memory on the web only: there is no path to
    // stream from there. On mobile this would load the whole file for nothing.
    withData: kIsWeb,
    type: allowedExtensions == null ? FileType.any : FileType.custom,
    allowedExtensions: allowedExtensions,
  );
  if (result == null || result.files.isEmpty) return null;
  final PlatformFile file = result.files.first;

  if (kIsWeb) {
    final Uint8List? bytes = file.bytes;
    if (bytes == null) return null;
    return PickedUpload(name: file.name, bytes: bytes);
  }
  final String? path = file.path;
  if (path == null) return null;
  return PickedUpload(name: file.name, path: path);
}
