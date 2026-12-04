import 'strings.dart';

/// Verantwortliche Person mit Anschrift und E-Mail – vor einer Veröffentlichung eintragen
/// (gleicher Text wie in docs/datenschutz.md).
const privacyContact = '[Name, Anschrift, E-Mail – vor der Veröffentlichung eintragen]';
const privacyDate = 'Dezember 2026';

/// Datenschutzerklärung als (Überschrift, Text)-Abschnitte in der aktuellen Sprache.
List<(String, String)> privacySections() => lang == 'en' ? _en : _de;

const _de = [
  (
    'Kurz gesagt',
    'Innerweather speichert alles nur auf deinem Gerät. Die App hat keinen Internetzugriff, '
        'überträgt keine Daten, nutzt keine Analyse-, Werbe- oder Tracking-Dienste und hat kein Benutzerkonto.'
  ),
  ('Verantwortlich', privacyContact),
  (
    'Welche Daten du einträgst',
    'Tageseinträge (Stimmung, Schlaf, Mahlzeiten, Gefühle, Belastungen wie Panik oder '
        'innere Unruhe samt Auslösern, Dankbarkeit), bei Auswahl „Frau“ Angaben zur Periode, im Bereich „Glaube“ '
        'Bibelstellen, Gebete und Gebetsanliegen sowie im Freundesbuch Namen, Geburtstage und Vorlieben anderer '
        'Personen. Dazu kommen Einstellungen wie Sprache und Erinnerungszeiten. Ein Teil davon sind Gesundheitsdaten '
        'und damit besonders schützenswert (Art. 9 DSGVO).'
  ),
  (
    'Wo die Daten liegen',
    'In einer Datenbank im privaten Speicherbereich der App, auf den andere Apps keinen '
        'Zugriff haben. Unter Android ist die automatische Cloud-Sicherung (Google-Konto) abgeschaltet. Unter iOS ist '
        'die Datenbank von der iCloud-Sicherung ausgenommen; nur Einstellungen wie Sprache können darin enthalten sein. '
        'Die Daten sind auf dem Gerät nicht zusätzlich verschlüsselt; schütze dein Handy deshalb mit einer Displaysperre.'
  ),
  (
    'Sicherungen',
    'Nur wenn du selbst „Exportieren“ wählst, entsteht eine Sicherungsdatei (ZIP). Sie ist nicht '
        'verschlüsselt und wird dort gespeichert, wo du es auswählst. Wer die Datei hat, kann deine Einträge lesen. '
        'Für diesen Ort (z. B. einen Cloud-Ordner) bist du selbst verantwortlich.'
  ),
  (
    'Benachrichtigungen',
    'Erinnerungen werden lokal auf dem Gerät geplant. Die Geburtstags-Erinnerung (standardmäßig '
        'aus) zeigt den Namen der Person und kann je nach Einstellung des Handys auf dem Sperrbildschirm sichtbar sein.'
  ),
  (
    'Daten anderer Personen',
    'Im Freundesbuch trägst du Angaben über andere Menschen ein. Sie bleiben ausschließlich '
        'auf deinem Gerät und dienen nur deinem persönlichen Gebrauch.'
  ),
  (
    'Löschen',
    'Einzelne Angaben änderst oder löschst du direkt in der App. Alle Daten entfernst du, indem du die App '
        'deinstallierst oder in den Android-Einstellungen ihre Daten löschst. Sicherungsdateien löschst du selbst.'
  ),
  (
    'Deine Rechte',
    'Da keine Daten an uns oder Dritte übertragen werden, liegen bei uns keine Daten über dich vor. '
        'Bei Fragen kannst du dich an die oben genannte Kontaktadresse wenden. Du hast außerdem das Recht, dich bei einer '
        'Datenschutz-Aufsichtsbehörde zu beschweren.'
  ),
  ('Stand', privacyDate),
];

const _en = [
  (
    'In short',
    'Innerweather stores everything only on your device. The app has no internet access, transmits no '
        'data, uses no analytics, advertising or tracking services and has no user account.'
  ),
  ('Responsible', privacyContact),
  (
    'What you enter',
    'Daily entries (mood, sleep, meals, feelings, strains such as panic or inner restlessness with '
        'their triggers, gratitude), period details if you chose “Woman”, Bible verses, prayers and prayer requests in '
        'the “Faith” area, and names, birthdays and likes of other people in the friend book, plus settings such as '
        'language and reminder times. Part of this is health data and therefore particularly sensitive (Art. 9 GDPR).'
  ),
  (
    'Where the data is stored',
    'In a database in the app’s private storage, which other apps cannot access. On '
        'Android, automatic cloud backup (Google account) is turned off. On iOS, the database is excluded from iCloud '
        'backup; only settings such as the language may be included. The data is not additionally encrypted on the '
        'device, so protect your phone with a screen lock.'
  ),
  (
    'Backups',
    'A backup file (ZIP) is only created when you choose “Export”. It is not encrypted and is saved where '
        'you choose. Anyone who has the file can read your entries. You are responsible for that location (e.g. a '
        'cloud folder).'
  ),
  (
    'Notifications',
    'Reminders are scheduled locally on the device. The birthday reminder (off by default) shows the '
        'person’s name and may be visible on the lock screen depending on your phone’s settings.'
  ),
  (
    'Other people’s data',
    'In the friend book you enter details about other people. They stay on your device only and '
        'are for your personal use.'
  ),
  (
    'Deleting',
    'You change or delete individual entries directly in the app. To remove all data, uninstall the app or '
        'clear its data in the Android settings. You delete backup files yourself.'
  ),
  (
    'Your rights',
    'Since no data is transmitted to us or third parties, we hold no data about you. If you have '
        'questions, use the contact address above. You also have the right to lodge a complaint with a data protection '
        'supervisory authority.'
  ),
  ('Last updated', privacyDate),
];
