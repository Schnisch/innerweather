import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/backup.dart';
import '../data/day_entry.dart';
import '../data/entry_store.dart';
import '../data/friend.dart';
import '../l10n/strings.dart';
import '../services/reminder.dart';
import '../services/system_settings.dart';

/// Gesamter Zustand der App: geladene Daten, der gerade bearbeitete Tag und alle Einstellungen.
/// Jede Änderung geht über diese Klasse, damit Speichern an genau einer Stelle passiert.
class AppState extends ChangeNotifier {
  bool loaded = false;
  Map<String, DayEntry> entries = {};

  /// Arbeitskopie des aktuellen Tages; wird verzögert in [entries] und die Datenbank geschrieben.
  DayEntry entry = DayEntry();
  String dayKey = '';

  String? gender; // 'frau' / 'mann', null = beim ersten Start noch nicht gewählt
  bool? spiritual; // Bereich „Glaube“; null = noch nicht gefragt
  int? reminder; // Minuten nach Mitternacht, null = aus
  String? reminderError;
  bool birthdayReminder = false; // Geburtstags-Erinnerung, Standard aus
  String? birthdayError;

  /// Android darf die App im Hintergrund einschränken → Erinnerungen können ausfallen.
  bool batteryOptimized = false;
  int dayStart = 0; // Stunde, ab der ein neuer Tag beginnt
  List<String> prayers = []; // tageübergreifend
  List<Friend> friends = [];
  bool askReminder = false; // Erinnerungs-Schritt beim ersten Start
  String? backupMessage;
  DateTime? lastBackup;
  DateTime? backupSnoozedUntil;

  /// Gesetzt, wenn ein Speichervorgang gescheitert ist; die Daten bleiben im Speicher und werden erneut geschrieben.
  String? saveError;
  int tab = 0;

  Timer? _saveTimer;

  /// Gescheiterte Schreibvorgänge je Ziel (z. B. „day:2026-12-01“); der jüngste ersetzt einen älteren.
  final _failedWrites = <String, Future<void> Function()>{};
  Timer? _dayTimer;
  bool _disposed = false;

  bool get showPeriod => gender == 'frau';
  bool get showFaith => spiritual == true;

  /// Datum des bearbeiteten Tages (berücksichtigt den Tagesbeginn).
  DateTime get day => DateTime.parse(dayKey);

  List<String> get tabs => ['today', if (showFaith) 'faith', 'friends', 'calendar'];
  String get currentTab => tabs[tab.clamp(0, tabs.length - 1)];

  Future<void> load() async {
    final r = await Future.wait([
      EntryStore.load(),
      EntryStore.loadGender(),
      EntryStore.loadLang(),
      EntryStore.loadReminder(),
      EntryStore.loadDayStart(),
      EntryStore.loadPrayers(),
      EntryStore.loadSpiritual(),
      EntryStore.loadFriends(),
      EntryStore.loadBirthdayReminder(),
      EntryStore.loadBackupInfo(),
    ]);
    entries = r[0] as Map<String, DayEntry>;
    gender = r[1] as String?;
    // Ohne gespeicherte Wahl: Gerätesprache, Englisch für alles außer Deutsch
    lang = r[2] as String? ?? (PlatformDispatcher.instance.locale.languageCode == 'de' ? 'de' : 'en');
    reminder = r[3] as int?;
    dayStart = r[4] as int;
    prayers = r[5] as List<String>;
    spiritual = r[6] as bool?;
    friends = r[7] as List<Friend>;
    birthdayReminder = r[8] as bool;
    final backupInfo = r[9] as ({DateTime? last, DateTime? snoozedUntil});
    lastBackup = backupInfo.last;
    backupSnoozedUntil = backupInfo.snoozedUntil;
    _openDay(_currentDayKey());
    loaded = true;
    // Tageswechsel auch erkennen, wenn die App über die Grenze hinweg offen bleibt
    // Jahreswechsel, neue Zeitzone o. Ä.: Geburtstage bei jedem Start frisch planen
    if (reminder != null) _background(_applyReminder()); // falls das Handy geplante Erinnerungen verworfen hat
    if (birthdayReminder) _background(_applyBirthdays());
    _refreshBatteryState();
    _dayTimer = Timer.periodic(const Duration(minutes: 1), (_) => syncDay());
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // asynchrone Speichervorgänge können nach dem Schließen enden
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    flush();
    _disposed = true;
    super.dispose();
  }

  // --- Speichern mit Fehlerprüfung ---

  /// Schreibt im Hintergrund. Scheitert es, bleibt der Stand im Speicher, die App zeigt eine Warnung
  /// und versucht es beim nächsten Speichern oder beim Zurückkehren in die App erneut.
  void _write(String target, Future<void> Function() write) {
    _failedWrites.remove(target);
    write().then((_) {
      if (_failedWrites.isEmpty && saveError != null) {
        saveError = null;
        notifyListeners();
      }
    }, onError: (Object _) {
      _failedWrites[target] = write;
      saveError = t('Speichern fehlgeschlagen. Ist der Gerätespeicher voll? Deine Eingaben bleiben erhalten, '
          'solange die App offen ist.');
      notifyListeners();
    });
  }

  /// Gescheiterte Schreibvorgänge erneut versuchen.
  void retryFailedWrites() {
    for (final MapEntry(:key, :value) in [..._failedWrites.entries]) {
      _write(key, value);
    }
  }

  /// Benachrichtigungen im Hintergrund planen; Fehler als Hinweis in den Einstellungen anzeigen.
  void _background(Future<void> task) => task.catchError((Object _) {
        reminderError = t('Erinnerungen konnten nicht geplant werden.');
        notifyListeners();
      });

  /// App kommt in den Vordergrund.
  void onResume() {
    retryFailedWrites();
    syncDay();
    _refreshBatteryState(); // z. B. nach Rückkehr aus den Akku-Einstellungen
  }

  Future<void> _refreshBatteryState() async {
    final optimized = await SystemSettings.isBatteryOptimized();
    if (optimized == batteryOptimized) return;
    batteryOptimized = optimized;
    notifyListeners();
  }

  // --- Tag bearbeiten und speichern ---

  String _currentDayKey() => dateKey(logicalDay(DateTime.now(), dayStart));

  void _openDay(String key) {
    dayKey = key;
    entry = entries[key]?.copy() ?? DayEntry();
  }

  /// Hat ein neuer Tag begonnen, wird der alte gespeichert und ein leerer Tag geöffnet.
  void syncDay() {
    if (!loaded) return;
    final key = _currentDayKey();
    if (key == dayKey) return;
    flush();
    _openDay(key);
    notifyListeners();
  }

  /// Ändert den aktuellen Tag; gespeichert wird kurz verzögert, damit nicht jeder Tastendruck schreibt.
  void edit(VoidCallback change) {
    change();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), flush);
  }

  /// Schreibt einen ausstehenden Stand sofort (nur den geänderten Tag).
  void flush() {
    retryFailedWrites();
    if (_saveTimer == null) return;
    _saveTimer!.cancel();
    _saveTimer = null;
    final key = dayKey;
    final saved = entry.copy();
    entries[key] = saved;
    _write('day:$key', () => EntryStore.saveDay(key, saved)); // nur der geänderte Tag wird geschrieben
  }

  void selectTab(int index) {
    flush(); // Kalender zeigt sofort den aktuellen Stand
    tab = index;
    notifyListeners();
  }

  /// Gebetsliste ändern und sofort speichern (gilt für alle Tage).
  void changePrayers(VoidCallback change) {
    change();
    notifyListeners();
    final snapshot = [...prayers];
    _write('prayers', () => EntryStore.savePrayers(snapshot));
  }

  // --- Einstellungen ---

  Future<void> setGender(String value, {bool firstStart = false}) async {
    await EntryStore.saveGender(value);
    gender = value;
    if (firstStart) askReminder = true;
    notifyListeners();
  }

  Future<void> setSpiritual(bool on) async {
    await EntryStore.saveSpiritual(on);
    spiritual = on;
    tab = 0; // Tab-Reihenfolge ändert sich, zurück zu „Heute“
    notifyListeners();
  }

  Future<void> setLang(String value) async {
    await EntryStore.saveLang(value);
    lang = value;
    notifyListeners();
    if (reminder != null) await _applyReminder(); // Text der Benachrichtigung übersetzen
    if (birthdayReminder) await _applyBirthdays();
  }

  Future<void> setDayStart(int hour) async {
    await EntryStore.saveDayStart(hour);
    dayStart = hour;
    notifyListeners();
    syncDay();
  }

  /// Schaltet die tägliche Erinnerung ein ([minutes]) oder aus (null).
  Future<void> setReminder(int? minutes) async {
    if (minutes != null && !await Reminder.requestPermission()) {
      reminderError = t('Benachrichtigungen sind blockiert. Erlaube sie in den Systemeinstellungen.');
      notifyListeners();
      return;
    }
    await EntryStore.saveReminder(minutes);
    reminder = minutes;
    reminderError = null;
    notifyListeners();
    await _applyReminder();
  }

  /// Geburtstags-Erinnerung ein- oder ausschalten.
  Future<void> setBirthdayReminder(bool on) async {
    if (on && !await Reminder.requestPermission()) {
      birthdayError = t('Benachrichtigungen sind blockiert. Erlaube sie in den Systemeinstellungen.');
      notifyListeners();
      return;
    }
    await EntryStore.saveBirthdayReminder(on);
    birthdayReminder = on;
    birthdayError = null;
    notifyListeners();
    await _applyBirthdays();
  }

  /// Plant für jeden Freund mit Geburtstag eine jährliche Benachrichtigung (oder entfernt alle, wenn aus).
  Future<void> _applyBirthdays() async {
    if (!birthdayReminder) return Reminder.cancelBirthdays();
    final now = DateTime.now();
    await Reminder.scheduleBirthdays([
      for (final f in friends)
        if (f.nextBirthday(now) case final date?)
          (
            when: date,
            title: t('Geburtstag heute'),
            body: '${f.name} ${t('hat heute Geburtstag. Melde dich doch mal!')}'
          ),
    ]);
  }

  void finishReminderSetup() {
    askReminder = false;
    notifyListeners();
  }

  Future<void> _applyReminder() async {
    final m = reminder;
    if (m == null) return Reminder.cancel();
    await Reminder.schedule(
        m ~/ 60, m % 60, t('Zeit für deinen Check-in'), t('Wie geht es dir heute? Halte dein inneres Wetter fest.'));
  }

  // --- Sicherung ---

  Backup toBackup() {
    flush(); // ausstehende Änderungen mitnehmen
    return (
      entries: entries,
      prayers: prayers,
      friends: friends,
      gender: gender,
      spiritual: spiritual,
      lang: lang,
      dayStart: dayStart,
    );
  }

  /// Ersetzt alle Daten durch die Sicherung.
  Future<void> restore(Backup backup) async {
    // Ungespeicherten Entwurf verwerfen, er würde sonst die Sicherung überschreiben
    _saveTimer?.cancel();
    _saveTimer = null;
    // Tage, Gebetsanliegen und Freunde in einer Transaktion; scheitert sie, bleibt alles wie es war
    await EntryStore.replaceAll(backup.entries, prayers: backup.prayers, friends: backup.friends);
    _failedWrites.clear(); // ältere gescheiterte Schreibvorgänge würden die Sicherung überschreiben
    saveError = null;
    await EntryStore.saveDayStart(backup.dayStart);
    if (backup.gender != null) await EntryStore.saveGender(backup.gender!);
    if (backup.spiritual != null) await EntryStore.saveSpiritual(backup.spiritual!);
    if (backup.lang != null) await EntryStore.saveLang(backup.lang!);

    entries = backup.entries;
    prayers = backup.prayers;
    friends = backup.friends;
    dayStart = backup.dayStart;
    gender = backup.gender ?? gender;
    spiritual = backup.spiritual ?? spiritual;
    lang = backup.lang ?? lang;
    tab = 0;
    _openDay(_currentDayKey());
    backupMessage = '${t('Wiederhergestellt')}: ${dayCount(backup.entries.length)}';
    notifyListeners();
    if (reminder != null) await _applyReminder(); // Text der Erinnerung in der Sprache der Sicherung
    if (birthdayReminder) await _applyBirthdays();
  }

  // --- Freundesbuch ---

  /// Legt einen Freund an oder übernimmt Änderungen (gleiche ID).
  void saveFriend(Friend friend) {
    friends = [
      for (final f in friends)
        if (f.id != friend.id) f,
      friend
    ];
    notifyListeners();
    _write('friend:${friend.id}', () => EntryStore.saveFriend(friend));
    if (birthdayReminder) _background(_applyBirthdays());
  }

  void deleteFriend(Friend friend) {
    friends = [
      for (final f in friends)
        if (f.id != friend.id) f
    ];
    notifyListeners();
    _write('friend:${friend.id}', () => EntryStore.deleteFriend(friend.id));
    if (birthdayReminder) _background(_applyBirthdays());
  }

  /// „Heute getroffen“: setzt das letzte Treffen auf heute.
  void metToday(Friend friend) => saveFriend(friend.copy()..lastMet = DateTime.now());

  /// Erinnerung an eine Sicherung: erst wenn es etwas zu verlieren gibt, dann alle 30 Tage („Später“ = 7 Tage Ruhe).
  bool backupDue(DateTime now) {
    if (entries.length < 7 && friends.isEmpty) return false;
    final snoozed = backupSnoozedUntil;
    if (snoozed != null && now.isBefore(snoozed)) return false;
    final last = lastBackup;
    return last == null || now.difference(last).inDays >= 30;
  }

  Future<void> markBackupExported() async {
    final now = DateTime.now();
    await EntryStore.saveLastBackup(now);
    lastBackup = now;
    backupMessage = t('Sicherung gespeichert.');
    notifyListeners();
  }

  Future<void> snoozeBackupReminder() async {
    final until = DateTime.now().add(const Duration(days: 7));
    await EntryStore.saveBackupSnooze(until);
    backupSnoozedUntil = until;
    notifyListeners();
  }

  void showBackupMessage(String? message) {
    backupMessage = message;
    notifyListeners();
  }
}
