<p align="center">
  <img src="assets/icon/icon.png" width="96" alt="Innerweather-Logo">
</p>

<h1 align="center">Innerweather</h1>

<p align="center">
  <b>Dein inneres Wetter im Blick – ein ruhiger, täglicher Check-in für Körper, Seele und Glauben.</b><br>
  Privat, offline und ohne Konto.
</p>

<p align="center">
  <img src="docs/screenshots/heute.png" width="260" alt="Tages-Check-in">
  &nbsp;&nbsp;
  <img src="docs/screenshots/uebersicht.png" width="260" alt="Monatsübersicht">
</p>

## Was ist Innerweather?

Innerweather hilft dir, jeden Tag in einer Minute festzuhalten, wie es dir geht – und mit der Zeit Muster zu
erkennen: Wann geht es dir gut, was belastet dich, wie hängen Schlaf, Stimmung und Beschwerden zusammen?

## Funktionen

- **Täglicher Check-in** – Stimmung von 1 bis 5, Schlaf, Essen, Gefühle und Dankbarkeit
- **Körperlich & Seelisch** – Beschwerden wie Panik, Stress oder innere Unruhe mit Tageszeit und Auslöser
- **Periode** (optional) – Stärke und Beschwerden mit eintragen
- **Glaube** (optional) – Bibelstelle des Tages und Gebetsanliegen
- **Monatskalender** – jeder Tag in der Farbe seiner Stimmung
- **Wochen- und Monatsübersicht** – das Wichtigste auf einen Blick, Details zum Aufklappen
- **Vertraute** – behalte im Blick, wann du dich bei wem mal wieder melden solltest, inklusive Geburtstagen
- **Erinnerung** – auf Wunsch eine tägliche Benachrichtigung zum Check-in
- **Deutsch & Englisch**

## Deine Daten gehören dir

- Alles bleibt **lokal auf deinem Handy** – keine Cloud, kein Konto, keine Werbung, kein Tracking
- Keine automatische Cloud-Sicherung durch Android oder iCloud
- Sicherung nur, wenn du sie willst: als ZIP-Datei exportieren und auf einem neuen Handy wiederherstellen

Details stehen in der [Datenschutzerklärung](docs/datenschutz.md).

## Installieren (Android)

1. Unter [**Releases**](../../releases) die neueste `app-release.apk` herunterladen.
2. Die Datei auf dem Handy öffnen. Beim ersten Mal fragt Android, ob die Installation aus dieser Quelle erlaubt
   werden soll – einmal bestätigen.
3. Fertig. Updates installierst du genauso; deine Einträge bleiben dabei erhalten.

> Eine iOS-Version gibt es derzeit nicht als Download.

---

## Für Entwickler

### Starten

```bash
flutter pub get
```

```bash
flutter run
```

iOS lässt sich nur auf einem Mac mit Xcode bauen.

### Speicherung

- Tage, Gebetsanliegen und Vertraute: SQLite-Datenbank `innerweather.db` im privaten App-Ordner
- Einstellungen (Profil, Sprache, Erinnerung, Tagesbeginn): `shared_preferences`
- Keine Cloud-Sicherung (Android: `allowBackup=false`; iOS: Datenbank-Ordner vom iCloud-Backup ausgenommen)
- Sicherung manuell über Export/Wiederherstellen als ZIP-Datei (unverschlüsselt); die App erinnert alle 30 Tage daran
- Gescheiterte Schreibvorgänge werden angezeigt und erneut versucht; Wiederherstellen läuft in einer Transaktion

### Veröffentlichen (Android)

Release-Builds brauchen einen eigenen Signierschlüssel; ohne ihn bricht `flutter build apk --release` bzw.
`flutter build appbundle` mit einer Meldung ab. Debug-Builds (Emulator, Android Studio) brauchen nichts.

1. Schlüssel einmalig erzeugen (Passwörter selbst wählen, Datei **sicher aufbewahren** – ohne sie keine Updates):

   ```bash
   keytool -genkey -v -keystore ~/innerweather-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. `android/key.properties` anlegen (steht in `.gitignore`, nie teilen oder einchecken):

   ```properties
   storePassword=<Passwort des Keystores>
   keyPassword=<Passwort des Schlüssels>
   keyAlias=upload
   storeFile=<vollständiger Pfad zu innerweather-upload.jks>
   ```

3. Bauen:

   ```bash
   flutter build appbundle
   ```

4. Datenschutzerklärung und Play-Console-Angaben: `docs/datenschutz.md`, `docs/play-store.md`
   (vorher Kontakt-Platzhalter ersetzen, auch in `lib/l10n/privacy.dart`).

### Texte ändern

- Deutsche Texte stehen direkt im Code (`lib/ui/…`) und sind zugleich Schlüssel für die englische Übersetzung in
  `lib/l10n/strings.dart`. Wer einen deutschen Text ändert, muss den Schlüssel dort genauso ändern, sonst fehlt die
  englische Übersetzung (es erscheint dann der deutsche Text).
- Antwortmöglichkeiten in `lib/data/categories.dart` (z. B. Schlaf „Gut/Geht so/Schlecht“) werden **gespeichert**. Diese bitte
  nicht umbenennen, sonst passen bereits gespeicherte Einträge nicht mehr.
- Datenschutzerklärung: `lib/l10n/privacy.dart` (in der App) und `docs/datenschutz.md` (für die Website) gleich halten.

### Code-Struktur

```
lib/
  main.dart                  App-Start
  theme.dart                 Farben, Schriften, Karten- und Eingabe-Stil
  l10n/strings.dart          Übersetzungen (Deutsch → Englisch), Datums- und Zahlformate
  l10n/privacy.dart          Datenschutzerklärung (in der App angezeigt)
  data/                      Datenschicht ohne Oberfläche
    categories.dart          Antwortmöglichkeiten und Kategorien des Check-ins
    day_entry.dart           Ein Tag (DayEntry, Meal), Datums-Schlüssel, Tagesbeginn
    friend.dart              Freund, Fälligkeit (3/8/12 Wochen) und Sortierung
    entry_store.dart         SQLite + shared_preferences, Übernahme alter Daten
    summary.dart             Zusammenfassung eines Zeitraums
    backup.dart              Sicherungsdatei erzeugen und prüfen
  services/reminder.dart     Tägliche Erinnerung und Geburtstage
  services/system_settings.dart  Akku-Prüfung (Android), iCloud-Ausnahme (iOS) über eigenen Kanal
  state/app_state.dart       Gesamter Zustand; jede Änderung und jedes Speichern läuft hierüber
  ui/
    home_page.dart           Einrichtung oder Tabs, je nach Stand
    backup_actions.dart      Export/Wiederherstellen mit System-Dialogen
    pickers.dart             Uhrzeit und Datum wählen
    onboarding/              Fragen beim ersten Öffnen
    today/  faith/  friends/  calendar/  settings/
    widgets/                 Wiederverwendbare Bausteine (Karten, Auswahl, Eingaben, Layout, Logo)
```
