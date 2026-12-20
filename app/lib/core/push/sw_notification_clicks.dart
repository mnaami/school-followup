/// Notification clicks forwarded by the service worker: web only.
Stream<Map<String, Object?>> serviceWorkerNotificationClicks() => const Stream.empty();

/// Closes the notifications shown by this origin's service workers: web only.
Future<void> closeShownWebNotifications() async {}
