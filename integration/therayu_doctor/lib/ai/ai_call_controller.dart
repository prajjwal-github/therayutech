import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'ai_channel.dart';
import 'pose_frame.dart';
import 'pose_interpolator.dart';
import 'skeleton_topology.dart';

/// ============================================================================
/// AI CALL CONTROLLER (doctor app)
/// ============================================================================
/// Everything the doctor's AI panel shows and does during a call.
///
/// The patient's app runs the AI stream; this side only sends commands over
/// the "ai-ctl" data channel and reads the results arriving on "ai". Nothing
/// here touches the call's audio or video.
/// ============================================================================
class AiCallController extends ChangeNotifier {
  AiCallController({
    required Stream<String> poseMessages,
    required Stream<Map<String, dynamic>> controlMessages,
    required Stream<bool> channelOpen,
    required bool Function(Map<String, dynamic>) send,
    required bool initiallyOpen,
  })  : _send = send,
        _channelOpen = initiallyOpen {
    _subs.add(poseMessages.listen(_onPose));
    _subs.add(controlMessages.listen(_onControl));
    _subs.add(channelOpen.listen(_onChannelOpen));
  }

  final bool Function(Map<String, dynamic>) _send;
  final List<StreamSubscription<dynamic>> _subs = <StreamSubscription<dynamic>>[];

  final PoseInterpolator interpolator = PoseInterpolator();

  bool _channelOpen;
  bool _enabled = false;
  AiState _patientState = AiState.off;
  String? _detail;
  PoseFrame? _latest;
  BodyMode _mode = BodyMode.upperBody;
  bool _hands = false;
  String? _lastServerError;

  // Voice guide on the patient's phone (see AiChannel: "guide", "guide_now").
  bool _guideOn = true;
  String _guideAlert = 'beep';
  DateTime? _readySince;

  // Result rate as seen by the doctor.
  final List<DateTime> _arrivals = <DateTime>[];

  // Rep counter (see [_countReps]).
  String? _repKey;
  int _reps = 0;
  bool _repUp = false;
  double? _repMin;
  double? _repMax;

  /// The patient app is reachable (the data channel is open).
  bool get channelOpen => _channelOpen;

  /// The doctor has AI analysis switched on.
  bool get enabled => _enabled;
  AiState get patientState => _patientState;
  String? get detail => _detail ?? _lastServerError;
  PoseFrame? get latest => _latest;
  BodyMode get mode => _mode;
  bool get handsOn => _hands;
  String? get repKey => _repKey;
  int get reps => _reps;

  /// The voice guide on the patient's phone is switched on.
  bool get guideOn => _guideOn;

  /// "beep" (default) or "siren".
  String get guideAlert => _guideAlert;

  /// Every body point the chosen view needs has been in frame for a second.
  bool get patientInPosition {
    final since = _readySince;
    return since != null &&
        DateTime.now().difference(since) >= const Duration(seconds: 1);
  }

  /// Results per second reaching the doctor, over the last two seconds.
  double get resultsPerSecond {
    final cutoff = DateTime.now().subtract(const Duration(seconds: 2));
    _arrivals.removeWhere((t) => t.isBefore(cutoff));
    return _arrivals.length / 2;
  }

  // --------------------------------------------------------------------------
  // COMMANDS
  // --------------------------------------------------------------------------

  void setEnabled(bool on) {
    _enabled = on;
    if (on) {
      _detail = null;
      _lastServerError = null;
      _send(<String, dynamic>{'t': 'ai_start', 'mode': _mode.wire});
      _sendGuide();
      _patientState = _channelOpen ? AiState.connecting : AiState.off;
    } else {
      _send(<String, dynamic>{'t': 'ai_stop'});
      _latest = null;
      _readySince = null;
      interpolator.reset();
      stopReps();
    }
    notifyListeners();
  }

  /// Switches the patient's voice guide on or off.
  void setGuide(bool on) {
    _guideOn = on;
    _sendGuide();
    notifyListeners();
  }

  /// Alert sound when the patient is out of position: "beep" or "siren".
  void setGuideAlert(String alert) {
    _guideAlert = alert == 'siren' ? 'siren' : 'beep';
    _sendGuide();
    notifyListeners();
  }

  /// Has the patient's phone say the current instruction straight away.
  void guideNow() {
    if (!_enabled || !_guideOn) return;
    _send(<String, dynamic>{'t': 'guide_now'});
  }

  void _sendGuide() {
    _send(<String, dynamic>{'t': 'guide', 'on': _guideOn, 'alert': _guideAlert});
  }

  void setMode(BodyMode mode) {
    _mode = mode;
    _server(<String, dynamic>{'type': 'set_mode', 'mode': mode.wire});
    notifyListeners();
  }

  void setHands(bool on) {
    _hands = on;
    _server(<String, dynamic>{'type': 'set_hands', 'on': on});
    notifyListeners();
  }

  void resetRom() => _server(<String, dynamic>{'type': 'reset_rom'});

  /// Starts counting repetitions of the movement measured by [angleKey].
  void startReps(String angleKey) {
    _repKey = angleKey;
    _reps = 0;
    _repUp = false;
    _repMin = null;
    _repMax = null;
    notifyListeners();
  }

  void stopReps() {
    _repKey = null;
    notifyListeners();
  }

  /// Plain-text ROM summary, for pasting into the assessment form.
  String romSummaryText() {
    final rom = _latest?.physio.romSummary ?? const <String, RomRecord>{};
    final lines = <String>[
      for (final e in rom.entries)
        if (e.value.hasData)
          '${prettyAngleName(e.key)}: ${e.value.min.toStringAsFixed(0)}° to '
              '${e.value.max.toStringAsFixed(0)}° '
              '(range ${e.value.sweep.toStringAsFixed(0)}°)',
    ];
    return lines.join('\n');
  }

  void _server(Map<String, dynamic> msg) {
    _send(<String, dynamic>{'t': 'server', 'msg': msg});
  }

  // --------------------------------------------------------------------------
  // INCOMING
  // --------------------------------------------------------------------------

  void _onChannelOpen(bool open) {
    _channelOpen = open;
    // The call renegotiated or the patient rejoined: pick up where we were.
    if (open && _enabled) {
      _send(<String, dynamic>{'t': 'ai_start', 'mode': _mode.wire});
      _sendGuide();
    }
    if (!open) {
      _patientState = AiState.off;
      _readySince = null;
    }
    notifyListeners();
  }

  void _onControl(Map<String, dynamic> msg) {
    switch (msg['t']) {
      case 'ai_status':
        _patientState = AiState.fromName(msg['state'] as String?);
        _detail = msg['detail'] as String?;
        if (_patientState == AiState.off) {
          _latest = null;
          _readySince = null;
          interpolator.reset();
        }
        notifyListeners();
        break;
      case 'server':
        final inner = msg['msg'];
        if (inner is Map && inner['type'] == 'error') {
          _lastServerError = '${inner['message'] ?? 'AI server error'}';
          notifyListeners();
        }
        break;
    }
  }

  void _onPose(String raw) {
    if (!_enabled) return;
    Map<String, dynamic> json;
    try {
      json = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final frame = PoseFrame.fromJson(json);

    // The unordered channel can deliver an old result after a newer one.
    final previous = _latest;
    if (previous != null && frame.seq >= 0 && frame.seq < previous.seq &&
        previous.seq - frame.seq < 1000) {
      return;
    }

    final now = DateTime.now();
    _arrivals.add(now);
    interpolator.push(frame.landmarks, at: now);
    _latest = frame;
    if (frame.telemetry.isReady) {
      _readySince ??= now;
    } else {
      _readySince = null;
    }
    _patientState = AiState.running;
    _mode = frame.bodyMode;
    _countReps(frame);
    notifyListeners();
  }

  /// Counts one rep each time the angle goes up past 70% of the range seen so
  /// far and comes back below 30%. The range adapts to the patient, and nothing
  /// is counted until the joint has moved at least 20°.
  void _countReps(PoseFrame frame) {
    final key = _repKey;
    if (key == null) return;
    final v = frame.angleState(key).value;
    if (v == null) return;
    _repMin = _repMin == null ? v : (v < _repMin! ? v : _repMin);
    _repMax = _repMax == null ? v : (v > _repMax! ? v : _repMax);
    final range = _repMax! - _repMin!;
    if (range < 20) return;
    final hi = _repMin! + range * 0.7;
    final lo = _repMin! + range * 0.3;
    if (!_repUp && v > hi) {
      _repUp = true;
    } else if (_repUp && v < lo) {
      _repUp = false;
      _reps++;
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    interpolator.dispose();
    super.dispose();
  }
}

/// "shoulder_abduction_left" -> "Shoulder abduction (L)".
String prettyAngleName(String key) {
  var side = '';
  var base = key;
  if (key.endsWith('_left')) {
    side = ' (L)';
    base = key.substring(0, key.length - 5);
  } else if (key.endsWith('_right')) {
    side = ' (R)';
    base = key.substring(0, key.length - 6);
  }
  final words = base.split('_').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return key;
  final text = words.join(' ');
  return '${text[0].toUpperCase()}${text.substring(1)}$side';
}
