import 'dart:typed_data';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'frame_capture_io.dart' if (dart.library.js_interop) 'frame_capture_web.dart'
    as impl;

/// One small JPEG taken from the call's own camera track.
class CapturedFrame {
  const CapturedFrame(this.jpeg, this.width, this.height);

  final Uint8List jpeg;

  /// Upright size of the picture, which is what the AI server normalises the
  /// landmarks against.
  final int width;
  final int height;
}

/// ============================================================================
/// FRAME CAPTURE
/// ============================================================================
/// Takes frames from the camera the call is already using. No second camera is
/// opened, so the call's video is not interrupted and the AI sees exactly the
/// picture the doctor sees.
///
/// Frames are shrunk to [targetWidth] and JPEG-compressed (about 10-15 KB)
/// before they leave the phone. The old integration posted full photos over
/// HTTP, which is where most of its 1-2 second delay came from.
///
///   web      draws the track into a canvas and asks the browser for a JPEG.
///   Android  flutter_webrtc's captureFrame(), then a resize and re-encode in
///            a background isolate.
/// ============================================================================
abstract class FrameCapture {
  factory FrameCapture(MediaStream stream, {int targetWidth}) = impl.PlatformFrameCapture;

  /// Null when no frame is available yet (camera starting, camera off).
  Future<CapturedFrame?> grab();

  void dispose();
}
