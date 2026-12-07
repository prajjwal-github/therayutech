import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_doctor/ai/ai_call_controller.dart';
import 'package:therayu_doctor/ai/ai_channel.dart';
import 'package:therayu_doctor/ai/pose_overlay.dart';

String pose(int seq, {double elbow = 90, bool ready = true}) => jsonEncode({
      'type': 'pose',
      'seq': seq,
      'landmarks': {
        'LEFT_SHOULDER': {'x': 0.4, 'y': 0.3, 'v': 0.99},
        'LEFT_ELBOW': {'x': 0.35, 'y': 0.45, 'v': 0.98},
      },
      'angles': {'elbow_flexion_left': elbow, 'detected_exercise': 'ELBOW REHAB'},
      'telemetry': {'person_detected': true, 'is_ready': ready},
      'physio': {
        'movement_quality_pct': 82,
        'rom_summary': {
          'elbow_flexion_left': {'min': 20, 'max': 140, 'current': elbow},
        },
      },
      'body_mode': 'UPPER_BODY',
      'frame_w': 240,
      'frame_h': 320,
    });

void main() {
  late StreamController<String> poses;
  late StreamController<Map<String, dynamic>> control;
  late StreamController<bool> open;
  late List<Map<String, dynamic>> sent;
  late AiCallController c;

  setUp(() {
    poses = StreamController<String>();
    control = StreamController<Map<String, dynamic>>();
    open = StreamController<bool>();
    sent = <Map<String, dynamic>>[];
    c = AiCallController(
      poseMessages: poses.stream,
      controlMessages: control.stream,
      channelOpen: open.stream,
      send: (m) {
        sent.add(m);
        return true;
      },
      initiallyOpen: true,
    );
  });

  tearDown(() => c.dispose());

  test('switching on sends ai_start with the mode; off sends ai_stop', () {
    c.setEnabled(true);
    expect(sent.last, {'t': 'ai_start', 'mode': 'UPPER_BODY'});
    c.setEnabled(false);
    expect(sent.last, {'t': 'ai_stop'});
  });

  test('settings are wrapped for the patient app to forward', () {
    c.setHands(true);
    expect(sent.last, {
      't': 'server',
      'msg': {'type': 'set_hands', 'on': true},
    });
    c.resetRom();
    expect((sent.last['msg'] as Map)['type'], 'reset_rom');
    for (final m in sent) {
      expect(AiChannel.forwardable, contains((m['msg'] as Map)['type']));
    }
  });

  test('results are ignored while off, shown while on, old ones dropped',
      () async {
    poses.add(pose(1));
    await pumpEventQueue();
    expect(c.latest, isNull);

    c.setEnabled(true);
    poses
      ..add(pose(5))
      ..add(pose(3)); // arrived late on the unordered channel
    await pumpEventQueue();
    expect(c.latest!.seq, 5);
    expect(c.patientState, AiState.running);
    expect(c.latest!.angleState('elbow_flexion_left').display, '90.0°');
    expect(c.romSummaryText(), contains('Elbow flexion (L): 20° to 140°'));
  });

  test('reps count full up-and-down cycles of the chosen joint', () async {
    c.setEnabled(true);
    c.startReps('elbow_flexion_left');
    var seq = 0;
    for (var rep = 0; rep < 3; rep++) {
      for (final a in [30.0, 60.0, 100.0, 140.0, 100.0, 60.0, 30.0]) {
        poses.add(pose(++seq, elbow: a));
      }
    }
    await pumpEventQueue();
    expect(c.reps, 3);
  });

  test('patient status updates and channel re-open resends ai_start', () async {
    c.setEnabled(true);
    control.add({'t': 'ai_status', 'state': 'failed', 'detail': 'login rejected'});
    await pumpEventQueue();
    expect(c.patientState, AiState.failed);
    expect(c.detail, 'login rejected');

    sent.clear();
    open.add(true);
    await pumpEventQueue();
    expect(sent.single['t'], 'ai_start');
  });

  test('videoRect matches cover and contain fit', () {
    const view = Size(400, 400);
    // 3:4 portrait picture.
    final cover = videoRect(view, 0.75, cover: true);
    expect(cover.width, 400);
    expect(cover.height, closeTo(533.3, 0.1));
    expect(cover.top, closeTo(-66.7, 0.1));
    final contain = videoRect(view, 0.75, cover: false);
    expect(contain.height, 400);
    expect(contain.width, 300);
    expect(contain.left, 50);
  });

  test('prettyAngleName', () {
    expect(prettyAngleName('shoulder_abduction_right'), 'Shoulder abduction (R)');
    expect(prettyAngleName('trunk_posture'), 'Trunk posture');
  });
}
