# mitspieler.app · Warteliste

Webseite für die Warteliste von mitspieler (NOUN Studio). Läuft über GitHub Pages unter https://mitspieler.app.

## Wichtige Dateien und Zugänge

| Was | Wo |
| --- | --- |
| Webseite | `index.html` (eine Datei, Stil und Skript drin) |
| Impressum / Datenschutz | `impressum.html`, `datenschutz.html` |
| Domain für GitHub Pages | `CNAME` (mitspieler.app) |
| Einladungslinks `/e/CODE` | `404.html` leitet auf `/?e=CODE` weiter |
| Google | `robots.txt`, `sitemap.xml`, strukturierte Daten im Kopf von `index.html` |
| Vorschaubild beim Teilen | `og.png` (1200 × 630) |
| Datenbank-Aufbau | `supabase/warteliste.sql` |

- Domain: mitspieler.app bei IONOS (Konto troedelradar@gmail.com), DNS zeigt auf GitHub Pages.
- Datenbank: Supabase-Projekt **mitspieler** in der Organisation NOUN Studio (Projekt-ID `txrhemmhajuslbwdbkem`, Region EU Irland).
- Anmeldungen ansehen: Supabase > Table Editor > `warteliste`, Übersicht pro Stadt in `anmeldungen_pro_stadt`.
- Café-Anfragen: Tabelle `partner_anfragen`.
- Flyer-Links: `?von=NAME` an die Adresse hängen, dann steht der Ort in der Spalte `quelle`.


## Partner-Flyer (QR-Codes)
Jeder Ort hat einen eigenen Link `https://mitspieler.app/?von=<kürzel>`. Das Kürzel landet in der Spalte `quelle` der Tabelle `warteliste`.
Wer über einen dieser Links kommt, sieht auf der Seite den Hinweis auf 3 Monate Plus (Liste `PARTNER` in index.html bzw. build/build.py).
Kürzel: fantasy, esg, khg, dav, cairo, buecherei, international, fas-thws, stv-thws, stuv-uni.
Anmeldungen pro Ort in Supabase: `select quelle, count(*) from warteliste group by quelle;`
