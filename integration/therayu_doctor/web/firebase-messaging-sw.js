// Browser push for Therayu (Firebase Cloud Messaging). The browser runs this
// even while the site's tab is closed, so pushes still show a notification.
//
// Our click handler is registered before Firebase's so it runs first: the
// backend sends no per-app link, so we open/focus this site ourselves.
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil((async () => {
    const windows = await clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const w of windows) {
      if (w.url.startsWith(self.registration.scope) && 'focus' in w) return w.focus();
    }
    return clients.openWindow(self.registration.scope);
  })());
});

// Must match firebase_core_web's supportedFirebaseJsSdkVersion.
importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-messaging-compat.js');

// Same values as lib/utils/firebase_web_config.dart.
const firebaseConfig = {
  apiKey: 'AIzaSyAW0Ux_hj4yo56RVqH5v-ecTGDDYwrYL1M',
  appId: '1:895957094995:web:46d2b827fb74ac0bb02ca6',
  messagingSenderId: '895957094995',
  projectId: 'theryau',
  authDomain: 'theryau.firebaseapp.com',
  storageBucket: 'theryau.firebasestorage.app',
};

if (firebaseConfig.apiKey && firebaseConfig.appId) {
  firebase.initializeApp(firebaseConfig);
  const messaging = firebase.messaging();

  // Pushes with a title/body are drawn by Firebase itself. Only data-only
  // pushes land here.
  messaging.onBackgroundMessage((payload) => {
    const data = payload.data || {};
    if (data.type === 'call_cancelled' && data.tag) {
      // The doctor hung up before the patient answered. Browsers expect every
      // push to show something, so replace the ringing notification (same
      // tag) with a missed-call one rather than just closing it.
      return self.registration.showNotification('Missed call', {
        body: (data.doctorName || 'Your doctor') + ' ended the call.',
        tag: data.tag,
        icon: 'icons/Icon-192.png',
      });
    }
  });
}
