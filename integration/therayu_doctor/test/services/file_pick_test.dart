import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/services/file_pick.dart';

/// The document library uploaded on Android only because every upload went
/// through `MultipartFile.fromPath`, and a file picked in a browser has no
/// filesystem path — only bytes. These cover the bytes path, which is the one
/// the web build takes.
void main() {
  test('a bytes-only upload becomes a named multipart part', () async {
    final upload = PickedUpload(
      name: 'blood-report.pdf',
      bytes: Uint8List.fromList(<int>[1, 2, 3, 4, 5]),
    );

    final part = await upload.toMultipartFile('file');

    expect(part.field, 'file');
    // The name has to survive: on the web it is the only handle the browser
    // gives us, and the backend files the document under it.
    expect(part.filename, 'blood-report.pdf');
    expect(part.length, 5);
  });

  test('an upload needs either a path or bytes', () {
    expect(
      () => PickedUpload(name: 'nothing.pdf'),
      throwsA(isA<AssertionError>()),
    );
  });
}
