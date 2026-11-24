import 'dart:js_interop';

@JS('showDuskSenseNotification')
external bool _showDuskSenseNotification(JSString title, JSString body);

@JS('requestDuskSenseNotificationPermission')
external JSPromise<JSString> _requestDuskSenseNotificationPermission();

void triggerBrowserNotification(String title, String body) {
  try {
    _showDuskSenseNotification(title.toJS, body.toJS);
  } catch (e) {
    // Graceful fallback
  }
}

Future<String> requestBrowserNotificationPermission() async {
  try {
    final promise = _requestDuskSenseNotificationPermission();
    final result = await promise.toDart;
    return result.toDart;
  } catch (e) {
    return 'default';
  }
}
