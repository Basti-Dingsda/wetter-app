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

// Seite zum Einschalten der Unwetter-Benachrichtigungen (DWD) per Web-Push.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../services/preferences_service.dart';
import '../../services/web_push/web_push.dart';

class PushPage extends StatefulWidget {
  const PushPage({super.key});

  @override
  State<PushPage> createState() => _PushPageState();
}

class _PushPageState extends State<PushPage> {
  bool _busy = false;
  String? _code;
  String? _error;

  Future<void> _enable(String place, String latLon) async {
    final parts = latLon.split(',');
    final lat = double.tryParse(parts.first.trim()) ?? 52.52;
    final lon = double.tryParse(parts.length > 1 ? parts[1].trim() : '') ?? 13.405;

    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await enableWebPush(place, lat, lon);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.startsWith('ok:')) {
        _code = result.substring(3);
      } else {
        final reason = result.replaceFirst('fehler:', '');
        _error = switch (reason) {
          'denied' =>
            'Mitteilungen wurden nicht erlaubt. Du kannst sie in den iPhone-Einstellungen unter Mitteilungen für die Wetter-App erlauben.',
          'unsupported' =>
            'Das geht nur, wenn die App vom Home-Bildschirm aus geöffnet ist (iPhone ab iOS 16.4) oder im Browser auf dem Mac.',
          _ => 'Das hat nicht geklappt: $reason',
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final place = settings.getLocation;
    final latLon = settings.getLatLon;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surface,
        title: const Text('Unwetter-Benachrichtigungen'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
        children: [
          Text(
            'Du bekommst eine Mitteilung, sobald der Deutsche Wetterdienst eine neue Warnung für $place herausgibt. Geprüft wird etwa alle 15 Minuten.',
            style: TextStyle(fontSize: 16, height: 1.4, color: scheme.onSurface),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : () => _enable(place, latLon),
            icon: _busy
                ? const SizedBox(
                    width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.notifications_active_outlined),
            label: Text('Für $place einschalten'),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
          ),
          if (_error != null) ...[
            const SizedBox(height: 20),
            Text(_error!, style: TextStyle(color: scheme.error, fontSize: 15, height: 1.4)),
          ],
          if (_code != null) ...[
            const SizedBox(height: 28),
            Text('Fast geschafft!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: scheme.onSurface)),
            const SizedBox(height: 8),
            Text(
              'Kopiere diesen Code und trage ihn bei GitHub als Secret „PUSH_CONFIG“ ein. Danach kommen die Warnungen automatisch.',
              style: TextStyle(fontSize: 15, height: 1.4, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _code!));
                HapticFeedback.lightImpact();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Code kopiert'), behavior: SnackBarBehavior.floating));
              },
              icon: const Icon(Icons.copy),
              label: const Text('Code kopieren'),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
            ),
            const SizedBox(height: 12),
            SelectableText(_code!,
                maxLines: 4,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
