import 'dart:js_interop';
import 'dart:ui' show Color;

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

@JS('wetterSetBackground')
external void _setBackground(JSString color);

String? _lastBackground;

// Färbt die Webseite hinter der App ein (auch den Streifen unten am iPhone).
void setWebBackground(Color c) {
  String h(double v) => (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final hex = '#${h(c.r)}${h(c.g)}${h(c.b)}';
  if (hex == _lastBackground) return;
  _lastBackground = hex;
  try {
    _setBackground(hex.toJS);
  } catch (_) {}
}
