// Prüft die DWD-Warnungen (Bright Sky) für den eingestellten Ort und
// schickt für jede neue Warnung eine Push-Mitteilung ans iPhone.
// Läuft per GitHub Actions (.github/workflows/unwetter-push.yml).
import fs from 'node:fs';
import webpush from 'web-push';

const VAPID_PUBLIC = 'BDMun32tFWzewqrp3BEQy4Cx_7yZdR-hfDrwltL6xOrEXe-oPfQXepZ_t7duxPYIFlzt07te20Qk7e8CnLiCYKY';
const STATE_FILE = process.env.STATE_FILE || 'state/gesendet.json';

const privateKey = process.env.VAPID_PRIVATE_KEY;
const configCode = process.env.PUSH_CONFIG;
if (!privateKey || !configCode) {
  console.log('Push ist noch nicht eingerichtet (Secrets fehlen). Nichts zu tun.');
  process.exit(0);
}

const config = JSON.parse(Buffer.from(configCode.trim(), 'base64').toString('utf8'));
webpush.setVapidDetails('https://basti-dingsda.github.io/wetter-app/', VAPID_PUBLIC, privateKey);

if (process.env.TESTNACHRICHT === 'true') {
  await webpush.sendNotification(config.sub, JSON.stringify({
    title: '✅ Testmitteilung',
    body: `Unwetterwarnungen für ${config.place} sind eingerichtet.`,
    tag: 'test',
    url: './',
  }), { TTL: 600, urgency: 'high' });
  console.log('Testmitteilung gesendet.');
}

let sent = {};
try { sent = JSON.parse(fs.readFileSync(STATE_FILE, 'utf8')); } catch { /* erster Lauf */ }

const url = `https://api.brightsky.dev/alerts?lat=${config.lat}&lon=${config.lon}`;
const res = await fetch(url);
if (!res.ok) { console.log('Bright Sky antwortet mit', res.status); process.exit(0); }
const { alerts = [] } = await res.json();

const now = Date.now();
let changed = false;
for (const a of alerts) {
  const id = a.alert_id || a.id;
  if (!id || sent[id]) continue;
  const end = a.expires ? Date.parse(a.expires) : now + 1;
  if (end < now) continue;

  const fmt = (iso) => iso ? new Date(iso).toLocaleString('de-DE', {
    timeZone: 'Europe/Berlin', weekday: 'short', hour: '2-digit', minute: '2-digit' }) : '';
  const zeit = [fmt(a.onset || a.effective), fmt(a.expires)].filter(Boolean).join(' bis ');
  const payload = JSON.stringify({
    title: `⚠️ ${a.headline_de || a.event_de || 'Unwetterwarnung'}`,
    body: `${config.place}${zeit ? ' · ' + zeit : ''}\n${(a.description_de || '').slice(0, 180)}`,
    tag: String(id),
    url: './',
  });

  try {
    await webpush.sendNotification(config.sub, payload, { TTL: 3600, urgency: 'high' });
    console.log('Gesendet:', a.headline_de);
    sent[id] = a.expires || new Date(now).toISOString();
    changed = true;
  } catch (e) {
    console.log('Senden fehlgeschlagen:', e.statusCode, e.body || e.message);
    if (e.statusCode === 404 || e.statusCode === 410) {
      console.log('Das Gerät ist nicht mehr angemeldet. Bitte in der App neu einschalten.');
      process.exitCode = 1;
      break;
    }
  }
}

// Alte Einträge aufräumen (abgelaufen vor über 2 Tagen)
for (const [id, exp] of Object.entries(sent)) {
  if (Date.parse(exp) < now - 2 * 86400000) { delete sent[id]; changed = true; }
}

if (changed) {
  fs.mkdirSync(STATE_FILE.split('/').slice(0, -1).join('/') || '.', { recursive: true });
  fs.writeFileSync(STATE_FILE, JSON.stringify(sent, null, 2));
}
console.log(`${alerts.length} Warnung(en) aktiv, ${Object.keys(sent).length} schon gemeldet.`);
