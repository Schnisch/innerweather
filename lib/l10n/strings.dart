// shortcut: einfache Map statt gen-l10n/ARB; reicht für 2 Sprachen, bei mehr Sprachen auf flutter gen-l10n umstellen.

/// Aktuelle Sprache: 'de' oder 'en'. Wird in HomePage per setState gesetzt.
String lang = 'de';

/// Übersetzt einen deutschen Text. Gespeicherte Werte (z. B. 'Morgens') bleiben deutsch.
String t(String de) => lang == 'en' ? (_en[de] ?? de) : de;

const _weekdaysDe = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
const _weekdaysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _monthsDe = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];
const _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// „1. Dezember“ bzw. „December 1“
String formatShort(DateTime d) =>
    lang == 'en' ? '${_monthsEn[d.month - 1]} ${d.day}' : '${d.day}. ${_monthsDe[d.month - 1]}';

String monthName(int month) => (lang == 'en' ? _monthsEn : _monthsDe)[month - 1];

/// „Mittwoch, 2. Dezember“ bzw. „Wednesday, December 2“
String formatDay(DateTime d) => lang == 'en'
    ? '${_weekdaysEn[d.weekday - 1]}, ${_monthsEn[d.month - 1]} ${d.day}'
    : '${_weekdaysDe[d.weekday - 1]}, ${d.day}. ${_monthsDe[d.month - 1]}';

/// Eine Nachkommastelle, im Deutschen mit Komma („3,5“).
String formatDecimal(double v) {
  final s = v.toStringAsFixed(1);
  return lang == 'en' ? s : s.replaceAll('.', ',');
}

/// „12. März 1995“ bzw. „March 12, 1995“
String formatDate(DateTime d) => lang == 'en' ? '${formatShort(d)}, ${d.year}' : '${formatShort(d)} ${d.year}';

/// „heute“, „gestern“, „vor 5 Tagen“, „vor 3 Wochen“ (ab 14 Tagen in Wochen).
String daysAgo(int days) {
  final en = lang == 'en';
  if (days <= 0) return en ? 'today' : 'heute';
  if (days == 1) return en ? 'yesterday' : 'gestern';
  if (days < 14) return en ? '$days days ago' : 'vor $days Tagen';
  return en ? '${days ~/ 7} weeks ago' : 'vor ${days ~/ 7} Wochen';
}

/// „1 Tag“ / „3 Tage“ bzw. „1 day“ / „3 days“.
String dayCount(int n) => '$n ${t(n == 1 ? 'Tag' : 'Tage')}';

List<String> get weekdayShort =>
    lang == 'en' ? const ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'] : const ['MO', 'DI', 'MI', 'DO', 'FR', 'SA', 'SO'];

const _en = {
  // Werte
  'Sehr gut': 'Very good',
  'Gut': 'Good',
  'Okay': 'Okay',
  'Nicht gut': 'Not good',
  'Schlecht': 'Bad',
  'Geht so': 'So-so',
  'Morgens': 'Morning',
  'Mittags': 'Midday',
  'Abends': 'Evening',
  'Ja': 'Yes',
  'Nein': 'No',
  'Leicht': 'Light',
  'Mittel': 'Medium',
  'Stark': 'Heavy',
  'Frau': 'Woman',
  'Mann': 'Man',
  // Heute
  'Heute': 'Today',
  'Kalender': 'Calendar',
  'Wie geht es dir heute?': 'How are you today?',
  'Halte fest, was dein inneres Wetter beeinflusst.': 'Capture what shapes your inner weather.',
  'Wie geht es mir heute?': 'How do I feel today?',
  'Periode': 'Period',
  'Stärke': 'Intensity',
  'Keine Auswahl = Nein': 'No selection = No',
  'Beschwerden?': 'Symptoms?',
  'Welche Beschwerden?': 'Which symptoms?',
  'Wie habe ich geschlafen?': 'How did I sleep?',
  'Panik gehabt?': 'Had panic?',
  'Mehrfachauswahl möglich': 'Multiple choice',
  'Gab es einen Auslöser?': 'Was there a trigger?',
  'Was hat es ausgelöst?': 'What triggered it?',
  'Entfernen': 'Remove',
  'Nicht stressresistent': 'Not stress-resistant',
  'Innere Unruhe': 'Inner restlessness',
  'Schnell emotional': 'Quickly emotional',
  'Mental bedrückend': 'Mentally weighed down',
  'Unterschwellig': 'Low-level',
  'Körperlich': 'Physical',
  'Seelisch': 'Emotional',
  'Glaube': 'Faith',
  'GEISTLICHES LEBEN': 'SPIRITUAL LIFE',
  'Möchtest du auch deinen Glauben festhalten?': 'Would you like to keep track of your faith?',
  'Dann bekommst du einen eigenen Bereich für Bibelstellen und Gebetsanliegen.':
      'You get your own area for Bible verses and prayer requests.',
  'Ja, gerne': 'Yes, please',
  'Nein, danke': 'No, thanks',
  'Bibelstellen und Gebetsanliegen im Bereich „Glaube“.': 'Bible verses and prayer requests in the “Faith” area.',
  'Bibelstelle': 'Bible verse',
  'Freunde': 'Friends',
  'Datenschutz': 'Privacy',
  'Alles bleibt auf deinem Gerät. Die App hat keinen Internetzugriff.':
      'Everything stays on your device. The app has no internet access.',
  'Datenschutzerklärung': 'Privacy policy',
  'Erinnerungen kommen nicht an?': 'Reminders not arriving?',
  'Manche Handys beenden Apps im Hintergrund, um Akku zu sparen. Öffne die App-Infos, tippe auf „Akku“ und wähle „Nicht eingeschränkt“.':
      'Some phones stop apps in the background to save battery. Open the app info, tap “Battery” and choose “Unrestricted”.',
  'Akku-Einstellungen öffnen': 'Open battery settings',
  'Speichern fehlgeschlagen. Ist der Gerätespeicher voll? Deine Eingaben bleiben erhalten, solange die App offen ist.':
      'Saving failed. Is the device storage full? Your entries are kept while the app stays open.',
  'Erneut versuchen': 'Try again',
  'Erinnerungen konnten nicht geplant werden.': 'Reminders could not be scheduled.',
  'Wiederherstellen fehlgeschlagen. Deine bisherigen Daten sind unverändert.':
      'Restore failed. Your existing data is unchanged.',
  'Deine Daten liegen nur auf diesem Handy und werden beim Deinstallieren gelöscht. Speichere ab und zu eine Sicherung, z. B. in „Downloads“. Sie ist nicht verschlüsselt – bewahre sie sicher auf.':
      'Your data is stored only on this phone and is deleted when you uninstall the app. Save a backup now and then, e.g. in “Downloads”. It is not encrypted, so keep it somewhere safe.',
  'Letzte Sicherung': 'Last backup',
  'Zeit für eine Sicherung': 'Time for a backup',
  'Du hast noch keine Sicherung. Ohne Sicherung sind deine Einträge bei Verlust oder Wechsel des Handys weg.':
      'You have no backup yet. Without one, your entries are gone if you lose or change your phone.',
  'Deine letzte Sicherung ist vom': 'Your last backup is from',
  'Jetzt sichern': 'Back up now',
  'Später': 'Later',
  'Geburtstags-Erinnerung': 'Birthday reminder',
  'Am Geburtstag um 9:00 Uhr eine Benachrichtigung für jeden Freund mit eingetragenem Geburtstag.':
      'A notification at 9:00 am on the birthday of every friend with a birthday entered.',
  'Geburtstag heute': 'Birthday today',
  'hat heute Geburtstag. Melde dich doch mal!': 'has a birthday today. Why not get in touch?',
  'FREUNDESBUCH': 'FRIEND BOOK',
  'Damit du niemanden aus den Augen verlierst.': 'So you never lose touch with anyone.',
  'Freund hinzufügen': 'Add friend',
  'Freund bearbeiten': 'Edit friend',
  'Noch keine Freunde eingetragen.': 'No friends added yet.',
  'Oft: alle 3 Wochen · Gelegentlich: alle 8 Wochen · Selten: alle 12 Wochen':
      'Often: every 3 weeks · Occasionally: every 8 weeks · Rarely: every 12 weeks',
  'Oft': 'Often',
  'Gelegentlich': 'Occasionally',
  'Selten': 'Rarely',
  'Treffen fällig': 'Time to meet up',
  'Letztes Treffen': 'Last met',
  'Noch kein Treffen eingetragen': 'No meeting recorded yet',
  'Heute getroffen': 'Met today',
  'Name': 'Name',
  'Wie oft möchtest du Zeit miteinander verbringen?': 'How often do you want to spend time together?',
  'Geburtstag': 'Birthday',
  'Vorlieben': 'Likes',
  'z. B. Lieblingsessen, Hobbys, Geschenkideen …': 'e.g. favourite food, hobbies, gift ideas …',
  'Nicht eingetragen': 'Not set',
  'Datum wählen': 'Select date',
  'Speichern': 'Save',
  'Löschen': 'Delete',
  'Freund löschen?': 'Delete friend?',
  'wird aus deinem Freundesbuch entfernt.': 'will be removed from your friend book.',
  'Datensicherung': 'Backup',
  'Exportieren': 'Export',
  'Wiederherstellen': 'Restore',
  'Sicherung exportieren': 'Export backup',
  'Sicherung wiederherstellen': 'Restore backup',
  'Du hattest Innerweather schon einmal?': 'Used Innerweather before?',
  'Sicherung gespeichert.': 'Backup saved.',
  'Die Sicherung konnte nicht gespeichert werden.': 'The backup could not be saved.',
  'Die Datei konnte nicht geöffnet werden.': 'The file could not be opened.',
  'Keine gültige Sicherungsdatei.': 'Not a valid backup file.',
  'Keine Innerweather-Sicherung.': 'Not an Innerweather backup.',
  'Die Sicherungsdatei ist beschädigt.': 'The backup file is damaged.',
  'Sicherung wiederherstellen?': 'Restore backup?',
  'Alle Einträge auf diesem Handy werden durch die Sicherung ersetzt.':
      'All entries on this phone will be replaced by the backup.',
  'Wiederhergestellt': 'Restored',
  'Wochenübersicht': 'Weekly overview',
  'Monatsübersicht': 'Monthly overview',
  'Für diesen Zeitraum gibt es noch keine Einträge.': 'There are no entries for this period yet.',
  'Eingetragene Tage': 'Days tracked',
  'von': 'of',
  'Tag': 'day',
  'Tage': 'days',
  'Häufigste Gefühle': 'Most common feelings',
  'meist': 'mostly',
  'Mahlzeit': 'meal',
  'Mahlzeiten': 'meals',
  'davon satt': 'of them filling',
  'mit Beschwerden': 'with symptoms',
  'Dafür war ich dankbar': 'I was grateful for',
  'mit Einträgen': 'with entries',
  'Bibelstellen': 'Bible verses',
  'Wie hat Gott heute in deinem Leben gewirkt?': 'How did God work in your life today?',
  'Was ist dir heute am meisten wichtig gewesen?': 'What mattered most to you today?',
  'Reflexion': 'Reflection',
  'Mein Gebet': 'My prayer',
  'Wo hast du Gott heute erlebt?': 'Where did you experience God today?',
  'Das Wichtigste heute …': 'The most important thing today …',
  'Was hat dich bewegt? Was nimmst du mit?': 'What moved you? What do you take away?',
  'Herr, …': 'Lord, …',
  'Kein Eintrag an diesem Tag.': 'No entry on this day.',
  'Beschwerden': 'Symptoms',
  'Schlaf': 'Sleep',
  'Gegessen': 'Eaten',
  'satt': 'full',
  'nicht satt': 'not full',
  'Gefühle': 'Feelings',
  'Auslöser': 'Trigger',
  'Geistliches Leben': 'Spiritual life',
  'Halte fest, was Gott dir heute sagt und wofür du betest.':
      'Capture what God is saying to you today and what you pray for.',
  'Bibelstelle des Tages': 'Bible verse of the day',
  'z. B. Psalm 23,1': 'e.g. Psalm 23:1',
  'Gebetsanliegen': 'Prayer requests',
  'Bleiben jeden Tag stehen, bis du sie rausnimmst.': 'They stay every day until you remove them.',
  'Anliegen hinzufügen': 'Add request',
  'Rausnehmen': 'Remove',
  'Welche Gefühle hatte ich?': 'What feelings did I have?',
  'Gefühl hinzufügen': 'Add feeling',
  'Was habe ich gegessen?': 'What did I eat?',
  'Mahlzeit hinzufügen': 'Add meal',
  'Satt?': 'Full?',
  'Dafür bin ich heute dankbar': 'Today I am grateful for',
  'Schreib etwas auf …': 'Write something down …',
  'Wird automatisch gespeichert.': 'Saved automatically.',
  'Deine Daten bleiben auf diesem Gerät.': 'Your data stays on this device.',
  // Erster Start
  'WILLKOMMEN': 'WELCOME',
  'Wer bist du?': 'Who are you?',
  'Damit zeigen wir dir nur die Fragen, die zu dir passen.': 'So we only show you the questions that fit you.',
  // Kalender
  'DEINE ÜBERSICHT': 'YOUR OVERVIEW',
  'Monatskalender': 'Monthly calendar',
  'Erkenne Zusammenhänge zwischen Stimmung, Periode und Symptomen.':
      'Spot connections between mood, period and symptoms.',
  'Erkenne Zusammenhänge zwischen Stimmung und Symptomen.': 'Spot connections between mood and symptoms.',
  'Vorheriger Monat': 'Previous month',
  'Nächster Monat': 'Next month',
  'Schwer': 'Hard',
  'Panik': 'Panic',
  'Stimmung': 'Mood',
  'Ø Stimmung': 'Ø Mood',
  'Periodentage': 'Period days',
  'Alles': 'Everything',
  'Nur Periode': 'Period only',
  'Erwartet': 'Expected',
  'Periode erwartet': 'Period expected',
  'Ø Zyklus': 'Avg. cycle',
  'Letzter Beginn': 'Last start',
  'Nächste Periode etwa am': 'Next period around',
  'geschätzt aus': 'estimated from',
  '1 Zyklus': '1 cycle',
  'Zyklen': 'cycles',
  'Trage deine Periode ein, dann wird hier dein Zyklus berechnet.': 'Log your period and your cycle will be calculated here.',
  'Ab der zweiten eingetragenen Periode wird die Zykluslänge berechnet.':
      'The cycle length is calculated from your second logged period on.',
  'Mit jedem täglichen Eintrag wird dein Monatsbild aussagekräftiger.':
      'Every daily entry makes your monthly picture clearer.',
  // Einstellungen
  'Einstellungen': 'Settings',
  'Profil': 'Profile',
  'Ausgeblendete Angaben bleiben gespeichert.': 'Hidden entries stay saved.',
  'Sprache': 'Language',
  'Tägliche Erinnerung': 'Daily reminder',
  'Uhrzeit wählen': 'Select time',
  'Tag beginnt um': 'Day starts at',
  'Einträge vor dieser Uhrzeit zählen zum Vortag.': 'Entries before this time count for the previous day.',
  'Abbrechen': 'Cancel',
  'Benachrichtigungen sind blockiert. Erlaube sie in den Systemeinstellungen.':
      'Notifications are blocked. Allow them in the system settings.',
  'Zeit für deinen Check-in': 'Time for your check-in',
  // Erster Start, Schritt 2
  'TÄGLICHE ERINNERUNG': 'DAILY REMINDER',
  'Wann möchtest du erinnert werden?': 'When should we remind you?',
  'Einmal am Tag erinnern wir dich an deinen Check-in.': 'Once a day we remind you of your check-in.',
  'Tippe auf die Uhrzeit, um sie zu ändern.': 'Tap the time to change it.',
  'Erinnerung aktivieren': 'Turn on reminder',
  'Überspringen': 'Skip',
  'Du kannst das jederzeit in den Einstellungen ändern.': 'You can change this anytime in the settings.',
  'Wie geht es dir heute? Halte dein inneres Wetter fest.': 'How are you today? Capture your inner weather.',
};
