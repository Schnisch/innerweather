# Innerweather

Flutter-App für den täglichen Wohlbefinden-Check-in (Körperlich, Seelisch, optional Glaube) mit Monatskalender,
Wochen- und Monatsübersicht und einem Freundesbuch, das an fällige Treffen erinnert. Alle Daten bleiben lokal auf dem Gerät.

## Starten

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run
```

iOS lässt sich nur auf einem Mac mit Xcode bauen.

## Speicherung

- Tage, Gebetsanliegen und Freunde: SQLite-Datenbank `innerweather.db` im privaten App-Ordner
- Einstellungen (Profil, Sprache, Erinnerung, Tagesbeginn): `shared_preferences`
- Keine Cloud-Sicherung (Android: `allowBackup=false`; iOS: Datenbank-Ordner vom iCloud-Backup ausgenommen)
- Sicherung manuell über Export/Wiederherstellen als ZIP-Datei (unverschlüsselt); die App erinnert alle 30 Tage daran
- Gescheiterte Schreibvorgänge werden angezeigt und erneut versucht; Wiederherstellen läuft in einer Transaktion

## Veröffentlichen (Android)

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

## Code-Struktur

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
test/
  data_test.dart             Datenschicht (Modell, Datenbank, Auswertung, Sicherung)
  app_test.dart              Abläufe in der App
  helpers.dart               Testdatenbank und App-Start für Tests
```
