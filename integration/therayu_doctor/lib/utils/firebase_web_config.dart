import 'package:firebase_core/firebase_core.dart';

// Firebase web app for browser push (Chrome / Edge / Safari).
//
// Values come from the Firebase console, project "theryau":
//   Project settings → General → Your apps → Web app → config
//   Project settings → Cloud Messaging → Web Push certificates → key pair
// None of these are secrets — they ship in the site's JavaScript anyway.
// Keep apiKey/appId in sync with web/firebase-messaging-sw.js.
//
// While any of them is blank, web push stays off and the web app behaves as it
// did before (no Firebase on web); Android is unaffected either way.
const String _webApiKey = 'AIzaSyAW0Ux_hj4yo56RVqH5v-ecTGDDYwrYL1M';
const String _webAppId = '1:895957094995:web:46d2b827fb74ac0bb02ca6';
const String webPushVapidKey =
    'BAVVKhzVbv2mbDwgq8uLLyAx6SBK4tahen1fWLSw6qMIUrx5s6lcf9QpEhLzljsDWeIEUeyHNCwXl79VmqCMXUM';

bool get webPushConfigured =>
    _webApiKey.isNotEmpty && _webAppId.isNotEmpty && webPushVapidKey.isNotEmpty;

const FirebaseOptions webFirebaseOptions = FirebaseOptions(
  apiKey: _webApiKey,
  appId: _webAppId,
  messagingSenderId: '895957094995',
  projectId: 'theryau',
  authDomain: 'theryau.firebaseapp.com',
  storageBucket: 'theryau.firebasestorage.app',
);
