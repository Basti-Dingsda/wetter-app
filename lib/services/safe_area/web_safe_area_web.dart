import 'dart:js_interop';

@JS('wetterSafeArea')
external JSNumber? _safeArea(JSString side);

double _read(String side) {
  try {
    return _safeArea(side.toJS)?.toDartDouble ?? 0;
  } catch (_) {
    return 0;
  }
}

double webSafeAreaTop() => _read('top');
double webSafeAreaBottom() => _read('bottom');
