import 'package:flutter/material.dart';

/// ============================================================================
/// VOICE GUIDE PHRASES (patient app)
/// ============================================================================
/// The AI server's camera validator sends one English `guidance_message` per
/// frame ("Please step back - feet not visible", "Move slightly to the right",
/// ...). The voice guide turns that into a fixed set of phrases so it can speak
/// and show them in the patient's language: English, Hindi or Marathi.
///
/// [GuidePhrase.classify] is the only place that reads the server's wording. If
/// the server gains a new message it falls through to [GuidePhrase.adjust], a
/// polite generic instruction, so the guide never goes silent or speaks raw
/// English to a Hindi or Marathi speaker.
/// ============================================================================
enum GuidePhrase {
  intro(
    Icons.record_voice_over,
    'The doctor has started the camera check. Please follow the instructions.',
    'डॉक्टर ने कैमरा जांच शुरू की है। कृपया निर्देशों का पालन करें।',
    'डॉक्टरांनी कॅमेरा तपासणी सुरू केली आहे. कृपया सूचनांचे पालन करा.',
  ),
  ready(
    Icons.check_circle,
    'Perfect, hold this position',
    'बहुत बढ़िया, इसी स्थिति में रहें',
    'छान, याच स्थितीत थांबा',
  ),
  noPerson(
    Icons.person_search,
    'Please stand in front of the camera',
    'कृपया कैमरे के सामने खड़े हों',
    'कृपया कॅमेऱ्यासमोर उभे राहा',
  ),
  trackingLost(
    Icons.zoom_out_map,
    'Step back so more of your body is visible',
    'थोड़ा पीछे हटें ताकि आपका शरीर ज़्यादा दिखे',
    'थोडं मागे सरका, म्हणजे तुमचं शरीर जास्त दिसेल',
  ),
  moveRight(
    Icons.arrow_forward,
    'Move slightly to the right',
    'थोड़ा दाईं ओर जाएं',
    'थोडं उजवीकडे सरका',
  ),
  moveLeft(
    Icons.arrow_back,
    'Move slightly to the left',
    'थोड़ा बाईं ओर जाएं',
    'थोडं डावीकडे सरका',
  ),
  stepBack(
    Icons.zoom_out_map,
    'Please step back from the camera',
    'कृपया कैमरे से थोड़ा पीछे हटें',
    'कृपया कॅमेऱ्यापासून थोडं मागे सरका',
  ),
  headNotVisible(
    Icons.arrow_upward,
    'Move back or tilt the camera up, your head is not fully visible',
    'थोड़ा पीछे हटें या कैमरा ऊपर करें, आपका सिर पूरा नहीं दिख रहा है',
    'थोडं मागे सरका किंवा कॅमेरा वर करा, तुमचं डोकं पूर्ण दिसत नाही',
  ),
  handsInFrame(
    Icons.back_hand,
    'Keep both hands inside the frame',
    'दोनों हाथ फ्रेम के अंदर रखें',
    'दोन्ही हात फ्रेममध्ये ठेवा',
  ),
  armsShouldersInFrame(
    Icons.crop_free,
    'Keep both arms and shoulders inside the frame',
    'दोनों बाहें और कंधे फ्रेम के अंदर रखें',
    'दोन्ही हात आणि खांदे फ्रेममध्ये ठेवा',
  ),
  upperBodyInFrame(
    Icons.crop_free,
    'Keep your head, shoulders and arms inside the frame',
    'अपना सिर, कंधे और बाहें फ्रेम के अंदर रखें',
    'तुमचं डोकं, खांदे आणि हात फ्रेममध्ये ठेवा',
  ),
  torsoForLegs(
    Icons.zoom_out_map,
    'Step back, your upper body must be visible for leg tracking',
    'थोड़ा पीछे हटें, पैरों की जांच के लिए आपका ऊपरी शरीर दिखना ज़रूरी है',
    'थोडं मागे सरका, पायांच्या तपासणीसाठी तुमचं वरचं शरीर दिसणं गरजेचं आहे',
  ),
  feetNotVisible(
    Icons.zoom_out_map,
    'Please step back, your feet are not visible',
    'कृपया थोड़ा पीछे हटें, आपके पैर नहीं दिख रहे हैं',
    'कृपया थोडं मागे सरका, तुमची पावलं दिसत नाहीत',
  ),
  hipsNotVisible(
    Icons.zoom_out_map,
    'Move back, your hips are not visible',
    'थोड़ा पीछे हटें, आपके कूल्हे नहीं दिख रहे हैं',
    'थोडं मागे सरका, तुमची कंबर दिसत नाही',
  ),
  kneesInFrame(
    Icons.crop_free,
    'Keep both knees inside the frame',
    'दोनों घुटने फ्रेम के अंदर रखें',
    'दोन्ही गुडघे फ्रेममध्ये ठेवा',
  ),
  legsAllInShot(
    Icons.zoom_out_map,
    'Step back so your body, hips, knees and feet are all visible',
    'थोड़ा पीछे हटें ताकि आपका धड़, कूल्हे, घुटने और पैर सब दिखें',
    'थोडं मागे सरका, म्हणजे तुमचं धड, कंबर, गुडघे आणि पावलं सगळं दिसेल',
  ),
  lowerBodyNotVisible(
    Icons.zoom_out_map,
    'Please step back, your lower body is not visible',
    'कृपया थोड़ा पीछे हटें, आपके शरीर का निचला हिस्सा नहीं दिख रहा है',
    'कृपया थोडं मागे सरका, तुमच्या शरीराचा खालचा भाग दिसत नाही',
  ),
  moveDown(
    Icons.arrow_downward,
    'Move down a little or adjust the camera angle',
    'थोड़ा नीचे आएं या कैमरे का कोण ठीक करें',
    'थोडं खाली या किंवा कॅमेऱ्याचा कोन बदला',
  ),
  armsInFrame(
    Icons.crop_free,
    'Keep both arms inside the frame',
    'दोनों बाहें फ्रेम के अंदर रखें',
    'दोन्ही हात फ्रेममध्ये ठेवा',
  ),
  fullBodyInFrame(
    Icons.crop_free,
    'Keep your full body inside the frame',
    'अपना पूरा शरीर फ्रेम के अंदर रखें',
    'तुमचं पूर्ण शरीर फ्रेममध्ये ठेवा',
  ),
  adjust(
    Icons.crop_free,
    'Please adjust your position so the doctor can see you',
    'कृपया अपनी स्थिति ठीक करें ताकि डॉक्टर आपको देख सकें',
    'कृपया तुमची जागा थोडी बदला, म्हणजे डॉक्टर तुम्हाला पाहू शकतील',
  );

  const GuidePhrase(this.icon, this.en, this.hi, this.mr);

  final IconData icon;
  final String en;
  final String hi;
  final String mr;

  /// Text in the app language ('en', 'hi' or 'mr'); English for anything else.
  String text(String languageCode) => switch (languageCode) {
        'hi' => hi,
        'mr' => mr,
        _ => en,
      };

  bool get isReady => this == GuidePhrase.ready;

  /// Maps one frame's telemetry onto a phrase. Order matters: it mirrors the
  /// order the server's `CameraValidator._guidance_for` checks things in.
  static GuidePhrase classify({
    required bool isReady,
    required bool personDetected,
    required String message,
  }) {
    if (isReady) return GuidePhrase.ready;
    final m = message.toLowerCase();
    if (!personDetected || m.startsWith('waiting')) return GuidePhrase.noPerson;
    if (m.contains('tracking lost')) return GuidePhrase.trackingLost;
    if (m.contains('move slightly to the right')) return GuidePhrase.moveRight;
    if (m.contains('move slightly to the left')) return GuidePhrase.moveLeft;
    if (m.contains('step back from the camera')) return GuidePhrase.stepBack;
    if (m.contains('head not fully visible')) return GuidePhrase.headNotVisible;
    if (m.contains('both hands inside')) return GuidePhrase.handsInFrame;
    if (m.contains('arms and shoulders')) return GuidePhrase.armsShouldersInFrame;
    if (m.contains('head, shoulders and arms')) return GuidePhrase.upperBodyInFrame;
    if (m.contains('torso must be in shot')) return GuidePhrase.torsoForLegs;
    if (m.contains('feet not visible')) return GuidePhrase.feetNotVisible;
    if (m.contains('hips not visible')) return GuidePhrase.hipsNotVisible;
    if (m.contains('both knees')) return GuidePhrase.kneesInFrame;
    if (m.contains('torso, hips, knees and feet')) return GuidePhrase.legsAllInShot;
    if (m.contains('lower body not visible')) return GuidePhrase.lowerBodyNotVisible;
    if (m.contains('move down')) return GuidePhrase.moveDown;
    if (m.contains('both arms inside')) return GuidePhrase.armsInFrame;
    if (m.contains('full body inside')) return GuidePhrase.fullBodyInFrame;
    return GuidePhrase.adjust;
  }
}

/// The alert sound the doctor picked for this call.
enum GuideAlert {
  beep('sounds/guide_beep.wav', Duration(milliseconds: 450)),
  siren('sounds/guide_siren.wav', Duration(milliseconds: 1700));

  const GuideAlert(this.asset, this.length);

  /// Asset path relative to `assets/`, as `AssetSource` expects.
  final String asset;

  /// How long the sound plays, so speech starts after it rather than over it.
  final Duration length;

  static GuideAlert fromWire(Object? wire) =>
      wire == 'siren' ? GuideAlert.siren : GuideAlert.beep;
}
