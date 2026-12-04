import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../services/system_settings.dart';
import 'day_entry.dart';
import 'friend.dart';

/// Speicher der App.
/// Tage und Gebetsanliegen liegen in SQLite (`innerweather.db` im privaten App-Ordner),
/// kleine Einstellungen weiterhin in shared_preferences.
class EntryStore {
  /// Alte Schlüssel aus der Zeit vor SQLite; werden beim ersten Öffnen übernommen.
  static const _key = 'innerweather:entries';
  static const _prayersKey = 'innerweather:prayers';

  /// Nur für Tests: andere Datenbank-Datei (z. B. inMemoryDatabasePath).
  static String? pathOverride;
  static Future<Database>? _db;

  /// Öffnet die Datenbank einmal; scheitert das, wird beim nächsten Zugriff erneut versucht.
  static Future<Database> _database() => _db ??= _open().catchError((Object error) {
        _db = null;
        throw error;
      });

  /// Nur für Tests: Datenbank schließen, damit der nächste Zugriff neu öffnet.
  static Future<void> close() async {
    final db = _db;
    _db = null;
    if (db == null) return;
    try {
      await (await db).close();
    } catch (_) {
      // war nie geöffnet
    }
  }

  static Future<Database> _open() async {
    final folder = await getDatabasesPath();
    final db = await openDatabase(
      pathOverride ?? '$folder/innerweather.db',
      version: 2,
      onCreate: (db, version) async {
        // mood/period als eigene Spalten für Auswertungen per SQL; `data` enthält den ganzen Tag (JSON)
        await db.execute('CREATE TABLE days (date TEXT PRIMARY KEY, mood INTEGER NOT NULL, '
            'period INTEGER NOT NULL, data TEXT NOT NULL)');
        await db.execute('CREATE TABLE prayers (position INTEGER PRIMARY KEY, text TEXT NOT NULL)');
        await db.execute(_friendsTable);
      },
      // Version 2: Freundesbuch
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await db.execute(_friendsTable);
      },
    );
    await _migrateFromPrefs(db);
    // iOS: Datenbank-Ordner nicht in iCloud sichern (Android: allowBackup=false im Manifest)
    if (pathOverride == null) await SystemSettings.excludeFromBackup(folder);
    return db;
  }

  /// Übernimmt einmalig die Daten aus shared_preferences.
  /// Die alten Schlüssel werden erst gelöscht, wenn die Übernahme gespeichert ist.
  static Future<void> _migrateFromPrefs(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final oldPrayers = prefs.getStringList(_prayersKey);
    if (raw == null && oldPrayers == null) return;

    var days = <String, DayEntry>{};
    if (raw != null) {
      try {
        days = (jsonDecode(raw) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, DayEntry.fromJson(v as Map<String, dynamic>)));
      } catch (_) {
        // Unlesbare Altdaten aufheben statt verwerfen
        await prefs.setString('$_key:backup', raw);
      }
    }
    await db.transaction((txn) async {
      for (final MapEntry(:key, :value) in days.entries) {
        // Vorhandene Tage in der Datenbank haben Vorrang (z. B. nach abgebrochener Übernahme)
        await txn.insert('days', _row(key, value), conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      if (oldPrayers != null && Sqflite.firstIntValue(await txn.rawQuery('SELECT COUNT(*) FROM prayers')) == 0) {
        await _writePrayers(txn, oldPrayers);
      }
    });
    await prefs.remove(_key);
    await prefs.remove(_prayersKey);
  }

  static const _friendsTable = 'CREATE TABLE friends (id INTEGER PRIMARY KEY, name TEXT NOT NULL, data TEXT NOT NULL)';

  static Map<String, Object?> _row(String date, DayEntry e) =>
      {'date': date, 'mood': e.mood, 'period': e.period, 'data': jsonEncode(e.toJson())};

  /// Alle Tage (für Kalender und Übersichten).
  static Future<Map<String, DayEntry>> load() async {
    final rows = await (await _database()).query('days');
    return {
      for (final r in rows)
        r['date']! as String: DayEntry.fromJson(jsonDecode(r['data']! as String) as Map<String, dynamic>),
    };
  }

  /// Speichert genau einen Tag (anlegen oder ersetzen).
  static Future<void> saveDay(String date, DayEntry entry) async =>
      (await _database()).insert('days', _row(date, entry), conflictAlgorithm: ConflictAlgorithm.replace);

  // --- Freundesbuch ---

  static Future<List<Friend>> loadFriends() async => [
        for (final r in await (await _database()).query('friends'))
          Friend.fromJson(jsonDecode(r['data']! as String) as Map<String, dynamic>),
      ];

  /// Legt einen Freund an oder ersetzt ihn (gleiche ID).
  static Future<void> saveFriend(Friend f) async =>
      (await _database()).insert('friends', {'id': f.id, 'name': f.name, 'data': jsonEncode(f.toJson())},
          conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<void> deleteFriend(int id) async =>
      (await _database()).delete('friends', where: 'id = ?', whereArgs: [id]);

  /// Ersetzt Tage, Gebetsanliegen und Freunde in einer Transaktion: alles oder nichts.
  /// Schlägt etwas fehl, bleiben die bisherigen Daten vollständig erhalten.
  static Future<void> replaceAll(Map<String, DayEntry> entries,
          {List<String> prayers = const [], List<Friend> friends = const []}) async =>
      (await _database()).transaction((txn) async {
        await txn.delete('days');
        for (final MapEntry(:key, :value) in entries.entries) {
          await txn.insert('days', _row(key, value));
        }
        await _writePrayers(txn, prayers);
        await txn.delete('friends');
        for (final f in friends) {
          await txn.insert('friends', {'id': f.id, 'name': f.name, 'data': jsonEncode(f.toJson())});
        }
      });

  static const _genderKey = 'innerweather:gender';

  /// 'frau', 'mann' or null before the first-launch choice.
  static Future<String?> loadGender() async => (await SharedPreferences.getInstance()).getString(_genderKey);

  static Future<void> saveGender(String gender) async =>
      (await SharedPreferences.getInstance()).setString(_genderKey, gender);

  static const _langKey = 'innerweather:lang';
  static const _reminderKey = 'innerweather:reminder';
  static const _dayStartKey = 'innerweather:dayStart';
  static const _spiritualKey = 'innerweather:spiritual';
  static const _birthdayKey = 'innerweather:birthdayReminder';
  static const _lastBackupKey = 'innerweather:lastBackup';
  static const _backupSnoozeKey = 'innerweather:backupSnoozedUntil';

  /// Zeitpunkt der letzten erfolgreichen Sicherung und bis wann die Erinnerung daran ruht.
  static Future<({DateTime? last, DateTime? snoozedUntil})> loadBackupInfo() async {
    final prefs = await SharedPreferences.getInstance();
    DateTime? read(String key) => DateTime.tryParse(prefs.getString(key) ?? '');
    return (last: read(_lastBackupKey), snoozedUntil: read(_backupSnoozeKey));
  }

  static Future<void> saveLastBackup(DateTime when) async =>
      (await SharedPreferences.getInstance()).setString(_lastBackupKey, when.toIso8601String());

  static Future<void> saveBackupSnooze(DateTime until) async =>
      (await SharedPreferences.getInstance()).setString(_backupSnoozeKey, until.toIso8601String());

  /// Geburtstags-Erinnerung an/aus (Standard: aus).
  static Future<bool> loadBirthdayReminder() async =>
      (await SharedPreferences.getInstance()).getBool(_birthdayKey) ?? false;

  static Future<void> saveBirthdayReminder(bool on) async =>
      (await SharedPreferences.getInstance()).setBool(_birthdayKey, on);

  /// Bereich „Geistliches Leben“ an/aus; null = beim ersten Öffnen noch nicht gefragt.
  static Future<bool?> loadSpiritual() async => (await SharedPreferences.getInstance()).getBool(_spiritualKey);

  static Future<void> saveSpiritual(bool on) async =>
      (await SharedPreferences.getInstance()).setBool(_spiritualKey, on);

  /// Gebetsanliegen gelten tageübergreifend, bis man sie rausnimmt.
  static Future<List<String>> loadPrayers() async => [
        for (final r in await (await _database()).query('prayers', orderBy: 'position')) r['text']! as String,
      ];

  static Future<void> savePrayers(List<String> prayers) async =>
      (await _database()).transaction((txn) => _writePrayers(txn, prayers));

  static Future<void> _writePrayers(Transaction txn, List<String> prayers) async {
    await txn.delete('prayers');
    for (final (i, text) in prayers.indexed) {
      await txn.insert('prayers', {'position': i, 'text': text});
    }
  }

  /// Stunde, ab der ein neuer Tag beginnt (Standard 0 = Mitternacht).
  static Future<int> loadDayStart() async => (await SharedPreferences.getInstance()).getInt(_dayStartKey) ?? 0;

  static Future<void> saveDayStart(int hour) async =>
      (await SharedPreferences.getInstance()).setInt(_dayStartKey, hour);

  /// 'de', 'en' or null (= Gerätesprache).
  static Future<String?> loadLang() async => (await SharedPreferences.getInstance()).getString(_langKey);

  static Future<void> saveLang(String lang) async => (await SharedPreferences.getInstance()).setString(_langKey, lang);

  /// Minuten nach Mitternacht oder null = Erinnerung aus.
  static Future<int?> loadReminder() async => (await SharedPreferences.getInstance()).getInt(_reminderKey);

  static Future<void> saveReminder(int? minutes) async {
    final prefs = await SharedPreferences.getInstance();
    minutes == null ? await prefs.remove(_reminderKey) : await prefs.setInt(_reminderKey, minutes);
  }
}
