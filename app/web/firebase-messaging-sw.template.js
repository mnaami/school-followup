// Firebase Cloud Messaging service worker, registered by the Firebase JS SDK
// when the app asks for a push token (scope /firebase-cloud-messaging-push-scope).
// The compat SDK version must match the one firebase_core_web loads
// (supportedFirebaseJsSdkVersion).
//
// TEMPLATE: tools/prepare-firebase.sh <dev|prod> writes firebase-messaging-sw.js
// (git-ignored) from this file with the build's web API key. Never put a key here.

// Registered before the SDK is loaded so it runs first and replaces the SDK's
// own click handling: a click focuses an open tab of the app (which then shows
// the child) or opens /children/<studentId>.
self.addEventListener('notificationclick', (event) => {
  event.stopImmediatePropagation();
  const notification = event.notification;
  notification.close();
  // Notifications shown by the SDK keep the FCM message under FCM_MSG; the
  // ones shown below carry the data directly.
  const raw = notification.data || {};
  const data = (raw.FCM_MSG && raw.FCM_MSG.data) || raw;
  const studentId =
    typeof data.studentId === 'string' && /^[A-Za-z0-9-]{1,64}$/.test(data.studentId) ? data.studentId : null;
  const path = studentId ? '/children/' + studentId : '/notifications';

  event.waitUntil((async () => {
    const tabs = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const tab of tabs) {
      if (new URL(tab.url).origin === self.location.origin) {
        await tab.focus();
        tab.postMessage({ type: 'hifz-notification-click', studentId });
        return;
      }
    }
    await self.clients.openWindow(new URL(path, self.location.origin).href);
  })());
});

importScripts('https://www.gstatic.com/firebasejs/13.1.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.1.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: '__FIREBASE_WEB_API_KEY__',
  authDomain: 'school-followup-518310.firebaseapp.com',
  projectId: 'school-followup-518310',
  storageBucket: 'school-followup-518310.firebasestorage.app',
  messagingSenderId: '638017147184',
  appId: '1:638017147184:web:4332b28770ec7872ce78f5',
});

firebase.messaging().onBackgroundMessage((payload) => {
  // The backend sends a notification payload, which the SDK shows itself.
  if (payload.notification) return;
  const data = payload.data || {};
  // The Arabic fallback title is a deliberate exception to the rule that every
  // string lives in app_ar.arb: a service worker cannot read the ARB/Flutter l10n.
  return self.registration.showNotification(data.title || 'متابعة الحفظ', {
    body: data.body || '',
    data,
    icon: '/icons/Icon-192.png',
    lang: 'ar',
    dir: 'rtl',
  });
});
