import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'guide_phrases.dart';
import 'pose_frame.dart';

/// ============================================================================
/// VOICE GUIDE (patient app)
/// ============================================================================
/// Talks the patient into the position the doctor needs while AI analysis is
/// on: it speaks the AI server's framing instruction in the app language,
/// plays an alert (beep, or a siren if the doctor chose it) when the patient is
/// out of position, and a "ding" plus "hold this position" once they are in.
///
/// Rules that keep it from getting in the way of the consultation:
///  * an instruction is spoken only after it has held steady for a moment, so
///    a flickering frame does not make it chatter;
///  * it speaks when the instruction changes, and repeats an unchanged one at
///    most every [_repeatEvery];
///  * while the doctor is talking (remote audio level above a threshold) it
///    waits, and if it was mid-sentence it stops. The banner keeps updating;
///  * the doctor can switch it off, pick the alert sound, or press
///    "Guide patient now" to have the current instruction said straight away.
///
/// Every TTS and audio call is wrapped: a phone without a Hindi voice or a
/// failing sound must never affect the call itself.
///
/// Audio note: the AudioPlayer is used with its default context on purpose.
/// audioplayers applies `AudioContext.audioMode` and `isSpeakerphoneOn`
/// globally on Android whenever a context is set, which would pull the phone
/// out of the WebRTC call's communication mode. Do not call setAudioContext.
/// ============================================================================
class VoiceGuide extends ChangeNotifier {
  VoiceGuide({required Future<double?> Function() remoteAudioLevel})
      : _remoteAudioLevel = remoteAudioLevel;

  final Future<double?> Function() _remoteAudioLevel;

  static const Duration _stableFor = Duration(milliseconds: 800);
  static const Duration _readyStableFor = Duration(milliseconds: 1000);
  static const Duration _repeatEvery = Duration(seconds: 8);
  static const Duration _minGap = Duration(milliseconds: 2500);
  static const Duration _alertEvery = Duration(seconds: 10);
  static const Duration _doctorHold = Duration(milliseconds: 1200);
  static const double _doctorLevel = 0.04;

  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  bool _ttsReady = false;
  bool _disposed = false;

  // Settings from the doctor.
  bool _enabled = true;
  GuideAlert _alert = GuideAlert.beep;

  // Patient's app language and the TTS voice resolved for it.
  String _language = 'en';
  final Map<String, String?> _voiceFor = <String, String?>{};

  // Whether AI frames are flowing.
  bool _running = false;
  bool _introDone = false;

  // What the latest frames say, and since when.
  GuidePhrase? _candidate;
  DateTime _candidateSince = DateTime.now();
  DateTime _lastFrameAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// No fresh AI result for this long (AI reconnecting, network hiccup): the
  /// guide goes quiet and hides the banner rather than repeat an old instruction.
  static const Duration _frameTimeout = Duration(seconds: 2);

  // What is on screen / was last said.
  GuidePhrase? _shown;
  GuidePhrase? _lastSpoken;
  DateTime _lastSpokenAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastUtterAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastAlertAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _readyAnnounced = false;
  bool _alertedThisEpisode = false;

  DateTime _doctorSpeakingUntil = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _forceUntil = DateTime.fromMillisecondsSinceEpoch(0);
  bool _speaking = false;
  bool _busy = false;

  Timer? _tick;
  Timer? _levelPoll;

  /// The doctor has the voice guide switched on.
  bool get enabled => _enabled;

  /// The phrase the banner shows, or null when there is nothing to show.
  GuidePhrase? get phrase => (_enabled && _running) ? _shown : null;

  /// Language the banner text should use.
  String get language => _language;

  // --------------------------------------------------------------------------
  // CONTROL
  // --------------------------------------------------------------------------

  /// Settings sent by the doctor: `{"t":"guide","on":true,"alert":"beep"}`.
  void applySettings({bool? on, Object? alert}) {
    if (on != null && on != _enabled) {
      _enabled = on;
      if (!on) _silence();
      if (on) _resetEpisode();
    }
    if (alert != null) _alert = GuideAlert.fromWire(alert);
    notifyListeners();
  }

  /// "Guide patient now": say the current instruction straight away, even if
  /// it was said a moment ago or the doctor is talking.
  void guideNow() {
    if (!_enabled || !_running) return;
    _lastSpoken = null;
    _lastUtterAt = DateTime.fromMillisecondsSinceEpoch(0);
    _readyAnnounced = false;
    _alertedThisEpisode = false;
    _forceUntil = DateTime.now().add(const Duration(seconds: 3));
    // Treat whatever is in view as already stable.
    _candidateSince = DateTime.now().subtract(_readyStableFor);
    _onTick();
  }

  /// App language: 'en', 'hi' or 'mr'. Called from the screen's build, so it
  /// must not notify; the banner picks the new language up on that rebuild.
  void setLanguage(String code) {
    _language = code;
  }

  /// AI frames started flowing.
  void start() {
    if (_running) return;
    _running = true;
    _introDone = false;
    _resetEpisode();
    unawaited(_initTts());
    _tick ??= Timer.periodic(const Duration(milliseconds: 250), (_) => _onTick());
    _levelPoll ??=
        Timer.periodic(const Duration(milliseconds: 400), (_) => _pollDoctorLevel());
    notifyListeners();
  }

  /// AI stopped: go quiet and clear the banner.
  void stop() {
    if (!_running) return;
    _running = false;
    _tick?.cancel();
    _tick = null;
    _levelPoll?.cancel();
    _levelPoll = null;
    _silence();
    _shown = null;
    _candidate = null;
    notifyListeners();
  }

  /// One AI result.
  void onFrame(PoseFrame? frame) {
    if (frame == null || !_running) return;
    _lastFrameAt = DateTime.now();
    final t = frame.telemetry;
    final next = GuidePhrase.classify(
      isReady: t.isReady,
      personDetected: t.personDetected,
      message: t.guidanceMessage,
    );
    if (next != _candidate) {
      _candidate = next;
      _candidateSince = DateTime.now();
    }
  }

  // --------------------------------------------------------------------------
  // SCHEDULING
  // --------------------------------------------------------------------------

  void _resetEpisode() {
    _lastSpoken = null;
    _readyAnnounced = false;
    _alertedThisEpisode = false;
  }

  void _onTick() {
    if (_disposed || !_running || !_enabled) return;
    final candidate = _candidate;
    if (candidate == null) return;
    final now = DateTime.now();
    if (now.difference(_lastFrameAt) > _frameTimeout) {
      if (_shown != null) {
        _shown = null;
        notifyListeners();
      }
      return;
    }
    final held = now.difference(_candidateSince);
    if (held < (candidate.isReady ? _readyStableFor : _stableFor)) return;

    if (_shown != candidate) {
      _shown = candidate;
      notifyListeners();
    }

    if (_busy) return;
    final forced = now.isBefore(_forceUntil);
    // Never cut off a sentence that is still being spoken, unless forced.
    if (!forced && _speaking) return;
    if (!forced && now.isBefore(_doctorSpeakingUntil)) return;
    if (!forced && now.difference(_lastUtterAt) < _minGap) return;

    if (!_introDone) {
      _introDone = true;
      unawaited(_say(GuidePhrase.intro));
      return;
    }

    if (candidate.isReady) {
      if (_readyAnnounced) return;
      _readyAnnounced = true;
      _alertedThisEpisode = false;
      unawaited(_say(candidate, sound: 'sounds/guide_ding.wav',
          soundLength: const Duration(milliseconds: 700)));
      return;
    }

    // Out of position.
    _readyAnnounced = false;
    final changed = candidate != _lastSpoken;
    final stale = now.difference(_lastSpokenAt) >= _repeatEvery;
    if (!changed && !stale && !forced) return;

    final alertDue = !_alertedThisEpisode || now.difference(_lastAlertAt) >= _alertEvery;
    if (alertDue) {
      _alertedThisEpisode = true;
      _lastAlertAt = now;
      unawaited(_say(candidate, sound: _alert.asset, soundLength: _alert.length, vibrate: true));
    } else {
      unawaited(_say(candidate));
    }
  }

  Future<void> _pollDoctorLevel() async {
    if (_disposed || !_running) return;
    double? level;
    try {
      level = await _remoteAudioLevel();
    } catch (_) {
      return;
    }
    if (level == null || level < _doctorLevel) return;
    _doctorSpeakingUntil = DateTime.now().add(_doctorHold);
    // The doctor started talking over the guide: let the doctor win.
    if (_speaking && DateTime.now().isAfter(_forceUntil)) {
      try {
        await _tts.stop();
      } catch (_) {}
      _speaking = false;
    }
  }

  // --------------------------------------------------------------------------
  // OUTPUT
  // --------------------------------------------------------------------------

  Future<void> _say(
    GuidePhrase phrase, {
    String? sound,
    Duration soundLength = Duration.zero,
    bool vibrate = false,
  }) async {
    _busy = true;
    final now = DateTime.now();
    _lastUtterAt = now;
    if (!phrase.isReady && phrase != GuidePhrase.intro) {
      _lastSpoken = phrase;
      _lastSpokenAt = now;
    }
    try {
      if (vibrate) {
        unawaited(HapticFeedback.heavyImpact());
      }
      if (sound != null) {
        try {
          await _player.stop();
          await _player.play(AssetSource(sound), volume: 0.9);
          await Future<void>.delayed(soundLength);
        } catch (e) {
          debugPrint('VoiceGuide sound failed: $e');
        }
      }
      if (_disposed || !_running || !_enabled) return;
      await _speak(phrase.text(_language));
    } finally {
      _busy = false;
    }
  }

  Future<void> _speak(String text) async {
    try {
      await _initTts();
      final voice = await _voiceForLanguage(_language);
      if (voice != null) await _tts.setLanguage(voice);
      await _tts.stop();
      _speaking = true;
      await _tts.speak(text);
    } catch (e) {
      _speaking = false;
      debugPrint('VoiceGuide speech failed: $e');
    }
  }

  void _silence() {
    _speaking = false;
    unawaited(_safe(() => _tts.stop()));
    unawaited(_safe(() => _player.stop()));
  }

  Future<void> _initTts() async {
    if (_ttsReady) return;
    _ttsReady = true;
    await _safe(() => _tts.awaitSpeakCompletion(false));
    await _safe(() => _tts.setSpeechRate(0.45));
    await _safe(() => _tts.setVolume(1.0));
    await _safe(() => _tts.setPitch(1.0));
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Speech as navigation-style guidance, so it ducks rather than steals
      // audio and stays clear of the call's own audio stream.
      await _safe(() => _tts.setAudioAttributesForNavigation());
    }
    _tts.setCompletionHandler(() => _speaking = false);
    _tts.setCancelHandler(() => _speaking = false);
    _tts.setErrorHandler((_) => _speaking = false);
  }

  /// The best installed voice for the app language. Marathi falls back to the
  /// Hindi voice (same script, mostly understandable) and then to English.
  Future<String?> _voiceForLanguage(String code) async {
    if (_voiceFor.containsKey(code)) return _voiceFor[code];
    final candidates = switch (code) {
      'mr' => const <String>['mr-IN', 'hi-IN', 'en-IN', 'en-US'],
      'hi' => const <String>['hi-IN', 'en-IN', 'en-US'],
      _ => const <String>['en-IN', 'en-US', 'en-GB'],
    };
    String? chosen;
    for (final c in candidates) {
      try {
        final ok = await _tts.isLanguageAvailable(c);
        if (ok == true || ok == 1) {
          chosen = c;
          break;
        }
      } catch (_) {}
    }
    _voiceFor[code] = chosen;
    return chosen;
  }

  static Future<void> _safe(Future<dynamic> Function() f) async {
    try {
      await f();
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    _tick?.cancel();
    _levelPoll?.cancel();
    unawaited(_safe(() => _tts.stop()));
    unawaited(_safe(() => _player.dispose()));
    super.dispose();
  }
}
