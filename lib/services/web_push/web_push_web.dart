import 'dart:js_interop';

@JS('wetterPushEnable')
external JSPromise<JSString> _enable(JSString place, JSNumber lat, JSNumber lon);

/// Fragt nach der Erlaubnis, meldet das Gerät für Push an und liefert
/// "ok:<Code>" oder "fehler:<Grund>".
Future<String> enableWebPush(String place, double lat, double lon) async {
  try {
    final result = await _enable(place.toJS, lat.toJS, lon.toJS).toDart;
    return result.toDart;
  } catch (e) {
    return 'fehler:$e';
  }
}
