import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:web/web.dart' as web;

import 'frame_capture.dart';

/// Web: plays the call's camera track in a hidden <video>, draws it into a
/// small canvas and lets the browser's own encoder make the JPEG (2-5 ms).
class PlatformFrameCapture implements FrameCapture {
  PlatformFrameCapture(this._stream, {this.targetWidth = 320});

  final MediaStream _stream;
  final int targetWidth;

  web.HTMLVideoElement? _video;
  web.HTMLCanvasElement? _canvas;
  web.CanvasRenderingContext2D? _ctx;

  web.HTMLVideoElement? _ensureVideo() {
    if (_video != null) return _video;
    try {
      // flutter_webrtc's web MediaStream wraps the browser stream as `jsStream`.
      final jsStream = (_stream as dynamic).jsStream as web.MediaStream;
      final video = web.document.createElement('video') as web.HTMLVideoElement
        ..muted = true
        ..autoplay = true
        ..playsInline = true
        ..srcObject = jsStream;
      // Safari only decodes frames for a video that is in the document.
      video.style
        ..position = 'fixed'
        ..width = '1px'
        ..height = '1px'
        ..opacity = '0'
        ..pointerEvents = 'none'
        ..left = '0'
        ..top = '0';
      web.document.body?.append(video);
      video.play().toDart.catchError((Object e) {
        debugPrint('[AI] hidden video play failed: $e');
        return null;
      });
      _video = video;
    } catch (e) {
      debugPrint('[AI] could not attach the camera track: $e');
    }
    return _video;
  }

  @override
  Future<CapturedFrame?> grab() async {
    final tracks = _stream.getVideoTracks();
    if (tracks.isEmpty || tracks.first.enabled == false) return null;

    final video = _ensureVideo();
    if (video == null || video.videoWidth == 0 || video.videoHeight == 0) {
      return null;
    }

    final width = targetWidth.clamp(160, video.videoWidth);
    final height = (video.videoHeight * width / video.videoWidth).round();

    var canvas = _canvas;
    if (canvas == null || canvas.width != width || canvas.height != height) {
      canvas = web.document.createElement('canvas') as web.HTMLCanvasElement
        ..width = width
        ..height = height;
      _canvas = canvas;
      _ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    }
    final ctx = _ctx;
    if (ctx == null) return null;

    // The raw camera frame, not the mirrored self-view: landmarks then line up
    // with what the doctor sees and keep the patient's real left and right.
    ctx.drawImage(video, 0, 0, width.toDouble(), height.toDouble());

    // toDataURL is synchronous. toBlob's callback can wait behind a busy
    // page for half a second or more, which would bring back the old lag.
    final url = canvas.toDataURL('image/jpeg', 0.7.toJS);
    final comma = url.indexOf(',');
    if (comma < 0) return null;
    final jpeg = base64Decode(url.substring(comma + 1));
    return CapturedFrame(jpeg, width, height);
  }

  @override
  void dispose() {
    final video = _video;
    if (video != null) {
      video.srcObject = null;
      video.remove();
    }
    _video = null;
    _canvas = null;
    _ctx = null;
  }
}
