// Checks the patient app's frame format against a running AI server.
//
//   AI_TEST_URL=ws://127.0.0.1:8765/ws AI_TEST_TOKEN=<jwt> \
//   AI_TEST_JPEG=path/to/person.jpg flutter test test/ai/ai_stream_wire_test.dart
//
// Skipped when AI_TEST_URL is not set, so the normal test run needs no server.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/ai/ai_stream_service.dart';
import 'package:therayu_user/ai/frame_capture.dart';
import 'package:therayu_user/ai/pose_frame.dart';

void main() {
  final url = Platform.environment['AI_TEST_URL'];
  final token = Platform.environment['AI_TEST_TOKEN'];
  final jpegPath = Platform.environment['AI_TEST_JPEG'];

  test('packFrame writes [uint32 LE len][JSON header][jpeg]', () {
    final jpeg = Uint8List.fromList(<int>[0xFF, 0xD8, 1, 2, 3, 0xFF, 0xD9]);
    final out = AiStreamService.packFrame(CapturedFrame(jpeg, 320, 240),
        seq: 7, mode: 'UPPER_BODY');
    final len = ByteData.sublistView(out).getUint32(0, Endian.little);
    final header = jsonDecode(utf8.decode(out.sublist(4, 4 + len))) as Map;
    expect(header['w'], 320);
    expect(header['h'], 240);
    expect(header['fmt'], 'jpeg');
    expect(header['mirror'], false);
    expect(header['seq'], 7);
    expect(header['mode'], 'UPPER_BODY');
    expect(out.sublist(4 + len), jpeg);
  });

  test('a packed frame comes back from the AI server as a call-format pose',
      () async {
    final jpeg = File(jpegPath!).readAsBytesSync();
    final uri = Uri.parse(url!).replace(queryParameters: <String, String>{
      'format': 'call',
      'token': ?token,
    });
    final ws = await WebSocket.connect(uri.toString());
    final poses = StreamController<Map<String, dynamic>>();
    ws.listen((data) {
      final msg = jsonDecode(data as String) as Map<String, dynamic>;
      if (msg['type'] == 'pose') poses.add(msg);
    });

    // Real size of the picture, from the JPEG's SOF0/SOF2 marker.
    final (w, h) = _jpegSize(jpeg);
    final sw = Stopwatch()..start();
    ws.add(AiStreamService.packFrame(CapturedFrame(jpeg, w, h),
        seq: 1, mode: 'UPPER_BODY'));
    final replies = StreamIterator(poses.stream);
    expect(await replies.moveNext().timeout(const Duration(seconds: 20)), isTrue);
    final msg = replies.current;
    final firstMs = sw.elapsedMilliseconds;

    // Steady state, one frame at a time (the first frame includes model warm-up).
    final times = <int>[];
    for (var seq = 2; seq < 22; seq++) {
      sw
        ..reset()
        ..start();
      ws.add(AiStreamService.packFrame(CapturedFrame(jpeg, w, h),
          seq: seq, mode: 'UPPER_BODY'));
      await replies.moveNext().timeout(const Duration(seconds: 5));
      times.add(sw.elapsedMilliseconds);
    }
    times.sort();
    await ws.close();

    final frame = PoseFrame.fromJson(msg);
    expect(frame.seq, 1);
    expect(frame.frameWidth, w);
    expect(frame.frameHeight, h);
    expect(frame.telemetry.personDetected, isTrue);
    expect(frame.landmarks['LEFT_SHOULDER'], isNotNull);
    expect(msg['hands_enabled'], isFalse);
    // ignore: avoid_print
    print('first frame $firstMs ms, then median ${times[times.length ~/ 2]} ms '
        '(max ${times.last} ms), '
        'reply ${utf8.encode(jsonEncode(msg)).length} bytes, '
        'frame ${jpeg.length} bytes');
  }, skip: url == null || jpegPath == null ? 'AI_TEST_URL / AI_TEST_JPEG not set' : false);
}

(int, int) _jpegSize(Uint8List b) {
  var i = 2;
  while (i < b.length) {
    if (b[i] != 0xFF) {
      i++;
      continue;
    }
    final marker = b[i + 1];
    final len = (b[i + 2] << 8) | b[i + 3];
    if (marker == 0xC0 || marker == 0xC2) {
      final h = (b[i + 5] << 8) | b[i + 6];
      final w = (b[i + 7] << 8) | b[i + 8];
      return (w, h);
    }
    i += 2 + len;
  }
  throw StateError('not a JPEG');
}
