// Liefert auf iPhone/iPad im Web die Ränder für Statusleiste und Home-Balken
// (CSS env(safe-area-inset-*)), weil Flutter Web diese nicht immer meldet.
export 'web_safe_area_stub.dart' if (dart.library.js_interop) 'web_safe_area_web.dart';
