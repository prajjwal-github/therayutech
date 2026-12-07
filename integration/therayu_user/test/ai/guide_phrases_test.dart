import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/ai/guide_phrases.dart';

/// Every message the AI server's CameraValidator can send (upper_body_ai,
/// src/camera_validator.py) must map to a specific phrase, never the generic
/// fallback, so the voice guide always says something the patient can act on.
void main() {
  GuidePhrase classify(String msg, {bool ready = false, bool person = true}) =>
      GuidePhrase.classify(isReady: ready, personDetected: person, message: msg);

  const cases = <String, GuidePhrase>{
    'Move slightly to the right': GuidePhrase.moveRight,
    'Move slightly to the left': GuidePhrase.moveLeft,
    'Please step back from the camera': GuidePhrase.stepBack,
    'Move back or tilt the camera up - head not fully visible':
        GuidePhrase.headNotVisible,
    'Keep both hands inside the frame': GuidePhrase.handsInFrame,
    'Keep both arms and shoulders inside the frame':
        GuidePhrase.armsShouldersInFrame,
    'Keep your head, shoulders and arms inside the frame':
        GuidePhrase.upperBodyInFrame,
    'Step back - your torso must be in shot for leg tracking to work':
        GuidePhrase.torsoForLegs,
    'Please step back - feet not visible': GuidePhrase.feetNotVisible,
    'Move back - hips not visible': GuidePhrase.hipsNotVisible,
    'Keep both knees inside the frame': GuidePhrase.kneesInFrame,
    'Step back so your torso, hips, knees and feet are all in shot':
        GuidePhrase.legsAllInShot,
    'Please step back - Lower body not visible': GuidePhrase.lowerBodyNotVisible,
    'Move down / Adjust camera angle': GuidePhrase.moveDown,
    'Keep both arms inside the frame': GuidePhrase.armsInFrame,
    'Keep your full body inside the frame': GuidePhrase.fullBodyInFrame,
    'Tracking lost - step back so more of your body is in view':
        GuidePhrase.trackingLost,
  };

  test('each server instruction maps to its phrase', () {
    cases.forEach((msg, expected) {
      expect(classify(msg), expected, reason: msg);
    });
  });

  test('ready wins over any message', () {
    expect(classify('✅ Upper Body Detected | Ready to Begin', ready: true),
        GuidePhrase.ready);
  });

  test('no person or waiting asks the patient to stand in front', () {
    expect(classify('Waiting for upper body detection...'), GuidePhrase.noPerson);
    expect(classify('anything', person: false), GuidePhrase.noPerson);
  });

  test('an unknown message falls back to the generic instruction', () {
    expect(classify('Some new server message'), GuidePhrase.adjust);
  });

  test('every phrase has English, Hindi and Marathi text', () {
    for (final p in GuidePhrase.values) {
      for (final lang in ['en', 'hi', 'mr']) {
        expect(p.text(lang).trim(), isNotEmpty, reason: '${p.name} $lang');
      }
      expect(p.text('hi'), isNot(p.en), reason: '${p.name} hi untranslated');
      expect(p.text('mr'), isNot(p.en), reason: '${p.name} mr untranslated');
    }
  });

  test('alert sound defaults to beep', () {
    expect(GuideAlert.fromWire('siren'), GuideAlert.siren);
    expect(GuideAlert.fromWire('beep'), GuideAlert.beep);
    expect(GuideAlert.fromWire(null), GuideAlert.beep);
  });
}
