import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:image/image.dart' as img;

import 'frame_capture.dart';

/// Android / iOS: captureFrame() hands back a full-size JPEG of the next camera
/// frame (already turned upright). The engine's native decoder shrinks it, and
/// the re-encode to a small JPEG runs off the UI thread.
class PlatformFrameCapture implements FrameCapture {
  PlatformFrameCapture(this._stream, {this.targetWidth = 320});

  final MediaStream _stream;
  final int targetWidth;

  @override
  Future<CapturedFrame?> grab() async {
    final tracks = _stream.getVideoTracks();
    if (tracks.isEmpty || tracks.first.enabled == false) return null;

    final ByteBuffer raw;
    try {
      raw = await tracks.first.captureFrame();
    } catch (e) {
      debugPrint('[AI] captureFrame failed: $e');
      return null;
    }

    final codec = await ui.instantiateImageCodec(
      raw.asUint8List(),
      targetWidth: targetWidth,
    );
    final picture = (await codec.getNextFrame()).image;
    final rgba = await picture.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = picture.width;
    final height = picture.height;
    picture.dispose();
    codec.dispose();
    if (rgba == null) return null;

    final jpeg = await compute(
      _encodeJpeg,
      _EncodeJob(rgba.buffer.asUint8List(), width, height),
    );
    return CapturedFrame(jpeg, width, height);
  }

  @override
  void dispose() {}
}

class _EncodeJob {
  const _EncodeJob(this.rgba, this.width, this.height);
  final Uint8List rgba;
  final int width;
  final int height;
}

Uint8List _encodeJpeg(_EncodeJob job) {
  final image = img.Image.fromBytes(
    width: job.width,
    height: job.height,
    bytes: job.rgba.buffer,
    numChannels: 4,
  );
  return img.encodeJpg(image, quality: 70);
}
