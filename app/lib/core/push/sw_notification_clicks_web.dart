import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Message type posted by `web/firebase-messaging-sw.js` to an open tab when
/// one of its notifications is clicked.
const _clickType = 'hifz-notification-click';

/// The `data` of each notification clicked while a tab of the app is open.
/// Only the student id is taken from the message.
Stream<Map<String, Object?>> serviceWorkerNotificationClicks() {
  final container = web.window.navigator.serviceWorker;
  late final StreamController<Map<String, Object?>> controller;
  final listener = ((web.MessageEvent event) {
    final data = event.data.dartify();
    if (data is Map && data['type'] == _clickType) {
      final sid = data['studentId'];
      controller.add({'studentId': sid is String ? sid : null});
    }
  }).toJS;
  controller = StreamController<Map<String, Object?>>.broadcast(
    onListen: () {
      container.addEventListener('message', listener);
      container.startMessages();
    },
    onCancel: () => container.removeEventListener('message', listener),
  );
  return controller.stream;
}

/// Closes the notifications shown by this origin's service workers (the
/// FCM one included), so the next user of the device does not see them.
Future<void> closeShownWebNotifications() async {
  final registrations = await web.window.navigator.serviceWorker.getRegistrations().toDart;
  for (final registration in registrations.toDart) {
    final shown = await registration.getNotifications().toDart;
    for (final notification in shown.toDart) {
      notification.close();
    }
  }
}
