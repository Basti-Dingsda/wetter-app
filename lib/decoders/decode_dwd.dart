/*
Copyright (C) <2026>  <Balint Maroti>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.

*/

// Unwetterwarnungen des Deutschen Wetterdienstes (DWD) über die kostenlose
// Bright-Sky-API (https://brightsky.dev). Kein API-Schlüssel nötig.
// Außerhalb Deutschlands oder bei Fehlern wird einfach eine leere Liste geliefert.

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_data.dart';

String _cap(String? s) {
  if (s == null || s.isEmpty) return "";
  return s[0].toUpperCase() + s.substring(1);
}

Future<List<WeatherAlert>> dwdGetWeatherAlerts(double lat, double lng, {String lang = "de"}) async {
  try {
    final uri = Uri.https("api.brightsky.dev", "/alerts", {
      "lat": lat.toString(),
      "lon": lng.toString(),
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return [];

    final body = jsonDecode(utf8.decode(response.bodyBytes));
    final List alerts = body["alerts"] ?? [];
    final location = body["location"];
    final String areas = location == null
        ? ""
        : [location["name"], location["district"], location["state"]]
            .where((e) => e != null && e.toString().isNotEmpty)
            .toSet()
            .join(", ");

    final suffix = lang == "de" ? "de" : "en";

    return alerts.map<WeatherAlert>((a) {
      final String desc = [a["description_$suffix"], a["instruction_$suffix"]]
          .where((e) => e != null && e.toString().isNotEmpty)
          .join("\n\n");
      return WeatherAlert(
        headline: a["headline_$suffix"] ?? a["headline_de"] ?? "",
        start: DateTime.tryParse(a["onset"] ?? a["effective"] ?? "")?.toLocal(),
        end: DateTime.tryParse(a["expires"] ?? "")?.toLocal(),
        desc: desc,
        event: _cap(a["event_$suffix"] ?? a["event_de"]),
        urgency: _cap(a["urgency"]),
        severity: _cap(a["severity"]),
        certainty: _cap(a["certainty"]),
        areas: areas,
      );
    }).toList();
  } catch (_) {
    return [];
  }
}
