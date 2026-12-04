import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:innerweather/data/backup.dart';
import 'package:innerweather/data/day_entry.dart';
import 'package:innerweather/data/entry_store.dart';
import 'package:innerweather/data/friend.dart';
import 'package:innerweather/data/summary.dart';
import 'package:innerweather/l10n/strings.dart';
import 'package:innerweather/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

void main() {
  useTestDatabase();

  test('DayEntry JSON round-trip', () {
    final e = DayEntry()
      ..mood = 3
      ..period = 2
      ..panic = ['Abends']
      ..triggerNotes = {'panic': 'Arbeit', 'stress': 'Termine'}
      ..feelings = ['Ruhig']
      ..meals = [Meal('Müsli', 'Ja')]
      ..gratitude = 'Sonne'
      ..faithNotes = {'prayer': 'Danke'};
    final back = DayEntry.fromJson(jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>);
    expect(back.toJson(), e.toJson());
    expect(DayEntry.fromJson({}).mood, 0); // alte/unvollständige Einträge
    expect(DayEntry.fromJson({}).meals, isEmpty);

    // Altes Format: Auslöser-Tags der Panik werden als Text übernommen
    final old = DayEntry.fromJson({
      'hasTriggers': 'Ja',
      'triggers': ['Arbeit', 'Bahn']
    });
    expect(old.triggerNotes, {'panic': 'Arbeit, Bahn'});

    // copy() ist tief: Änderungen am Entwurf verändern den gespeicherten Tag nicht
    final c = e.copy()..meals.first.full = 'Nein';
    expect(e.meals.first.full, 'Ja');
    expect(c.meals.first.full, 'Nein');
  });

  test('Monats-Durchschnitt und Periodentage', () {
    final entries = {
      '2026-11-01': DayEntry()
        ..mood = 2
        ..period = 1,
      '2026-11-02': DayEntry()..mood = 5,
      '2026-11-03': DayEntry(),
      '2026-10-31': DayEntry()
        ..mood = 1
        ..period = 3,
    };
    lang = 'de';
    final s = summarize(entries, DateTime(2026, 11, 1), DateTime(2026, 11, 30));
    expect(formatDecimal(s.avgMood!), '3,5');
    expect(s.periodDays, 1);
    expect(summarize(entries, DateTime(2026, 12, 1), DateTime(2026, 12, 31)).avgMood, isNull);
  });

  test('summarize fasst einen Zeitraum zusammen', () {
    final all = {
      '2026-11-30': DayEntry()..mood = 5, // außerhalb
      '2026-12-01': DayEntry()
        ..mood = 2
        ..sleep = 'Gut'
        ..feelings = ['Müde', 'Ruhig']
        ..panic = ['Abends']
        ..triggerNotes = {'panic': 'Bahn'}
        ..meals = [Meal('Pasta', 'Ja'), Meal('Apfel', 'Nein')]
        ..period = 2
        ..periodSymptoms = 'Ja'
        ..gratitude = 'Sonne',
      '2026-12-03': DayEntry()
        ..mood = 4
        ..sleep = 'Gut'
        ..feelings = ['Müde']
        ..panic = ['Morgens', 'Abends']
        ..triggerNotes = {'panic': 'Bahn'} // doppelt → einmal
        ..bibleVerse = 'Psalm 23',
    };
    final s = summarize(all, DateTime(2026, 12, 1), DateTime(2026, 12, 7));
    expect((s.days, s.totalDays), (2, 7));
    expect(s.avgMood, 3.0);
    expect(s.moodCounts, {2: 1, 4: 1});
    expect(s.sleep, {'Gut': 2});
    expect(s.topFeelings.first.key, 'Müde');
    expect(s.symptomDays('panic'), 2);
    expect(s.commonTime('panic'), 'Abends');
    expect(s.triggers('panic'), ['Bahn']);
    expect((s.meals, s.mealsFull), (2, 1));
    expect((s.periodDays, s.avgPeriod, s.periodSymptomDays), (1, 2.0, 1));
    expect(s.gratitude, ['Sonne']);
    expect(s.faithDays, 1);
    expect(s.bibleVerses, ['Psalm 23']);
    expect(summarize(all, DateTime(2026, 12, 10), DateTime(2026, 12, 16)).days, 0);
  });

  test('Sicherung: Export und Wiederherstellen ergeben dieselben Daten', () {
    final day = DayEntry()
      ..mood = 2
      ..feelings = ['Ruhig']
      ..meals = [Meal('Pasta', 'Ja')]
      ..triggerNotes = {'panic': 'Bahn'}
      ..faithNotes = {'prayer': 'Herr, danke.'};
    final text = exportBackup((
      entries: {'2026-12-01': day},
      prayers: ['Für Mama'],
      friends: [
        Friend(id: 7, name: 'Anna', frequency: 'Oft', lastMet: DateTime(2026, 11, 20), birthday: DateTime(1995, 3, 12))
      ],
      gender: 'frau',
      spiritual: true,
      lang: 'de',
      dayStart: 4,
    ));
    expect(text, contains('"format": "innerweather-backup"'));

    final b = parseBackup(text);
    expect(b.entries.keys, ['2026-12-01']);
    expect(b.entries['2026-12-01']!.toJson(), day.toJson());
    expect(b.prayers, ['Für Mama']);
    expect(b.friends.single.toJson(), {
      'id': 7,
      'name': 'Anna',
      'frequency': 'Oft',
      'lastMet': '2026-11-20',
      'birthday': '1995-03-12',
      'likes': '',
    });
    expect(parseBackup('{"format": "innerweather-backup"}').friends, isEmpty); // ältere Sicherungen ohne Freunde
    expect((b.gender, b.spiritual, b.lang, b.dayStart), ('frau', true, 'de', 4));
  });

  test('Sicherung als ZIP', () {
    final day = DayEntry()
      ..mood = 3
      ..periodNotes = 'Bauchkrämpfe';
    final Backup backup = (
      entries: {'2026-12-01': day},
      prayers: ['Für Mama'],
      friends: [Friend(id: 1, name: 'Anna')],
      gender: 'frau',
      spiritual: true,
      lang: 'de',
      dayStart: 0,
    );
    final zip = exportBackupZip(backup);
    expect(isZip(zip), isTrue);

    final back = parseBackupZip(zip);
    expect(back.entries['2026-12-01']!.toJson(), day.toJson());
    expect(back.friends.single.name, 'Anna');

    expect(() => parseBackupZip([0x50, 0x4B, 1, 2, 3, 4]), throwsFormatException); // kaputte ZIP
    expect(isZip(utf8.encode('{"format": "innerweather-backup"}')), isFalse); // alte JSON-Sicherung
  });

  test('Sicherung: ungültige Dateien werden abgelehnt', () {
    expect(() => parseBackup('kein json'), throwsFormatException);
    expect(() => parseBackup('{"format": "etwas anderes"}'), throwsFormatException);
    expect(() => parseBackup('{"format": "innerweather-backup", "entries": {"2026-12-01": 5}}'), throwsFormatException);
    // Unbekannte Werte werden nicht übernommen
    final b = parseBackup('{"format": "innerweather-backup", "settings": {"gender": "x", "lang": "fr", "dayStart": 99},'
        ' "entries": {"kein-datum": {}, "2026-12-01": {"mood": 3}}}');
    expect((b.gender, b.lang, b.dayStart), (null, null, 0));
    expect(b.entries.keys, ['2026-12-01']);
  });

  test('SQLite: alte Daten werden einmalig übernommen und danach aus shared_preferences gelöscht', () async {
    final day = DayEntry()
      ..mood = 3
      ..feelings = ['Ruhig'];
    SharedPreferences.setMockInitialValues({
      'innerweather:entries': jsonEncode({'2026-12-01': day.toJson()}),
      'innerweather:prayers': ['Für Mama', 'Neue Arbeit'],
      'innerweather:gender': 'frau',
    });

    final loaded = await EntryStore.load();
    expect(loaded.keys, ['2026-12-01']);
    expect(loaded['2026-12-01']!.toJson(), day.toJson());
    expect(await EntryStore.loadPrayers(), ['Für Mama', 'Neue Arbeit']);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('innerweather:entries'), isNull); // übernommen → alter Schlüssel weg
    expect(prefs.getStringList('innerweather:prayers'), isNull);
    expect(prefs.getString('innerweather:gender'), 'frau'); // Einstellungen bleiben, wo sie sind
  });

  test('SQLite: unlesbare Altdaten werden aufgehoben statt verworfen', () async {
    SharedPreferences.setMockInitialValues({'innerweather:entries': 'kaputt{'});
    expect(await EntryStore.load(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('innerweather:entries:backup'), 'kaputt{');
  });

  test('SQLite: einzelne Tage speichern, ersetzen und nach Neustart wieder lesen', () async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('innerweather_test');
    EntryStore.pathOverride = '${dir.path}/innerweather.db';
    addTearDown(() async {
      await EntryStore.close();
      EntryStore.pathOverride = inMemoryDatabasePath;
      dir.deleteSync(recursive: true);
    });

    await EntryStore.saveDay('2026-12-01', DayEntry()..mood = 2);
    await EntryStore.saveDay('2026-12-02', DayEntry()..mood = 4);
    await EntryStore.saveDay('2026-12-01', DayEntry()..mood = 5); // ersetzt, nicht doppelt
    await EntryStore.savePrayers(['A', 'B', 'C']);

    await EntryStore.close(); // wie ein App-Neustart
    final days = await EntryStore.load();
    expect({for (final MapEntry(:key, :value) in days.entries) key: value.mood}, {'2026-12-01': 5, '2026-12-02': 4});
    expect(await EntryStore.loadPrayers(), ['A', 'B', 'C']); // Reihenfolge bleibt

    await EntryStore.replaceAll({'2026-11-30': DayEntry()..mood = 1}, prayers: ['X']);
    expect((await EntryStore.load()).keys, ['2026-11-30']);
    expect(await EntryStore.loadPrayers(), ['X']);
  });

  group('Freundesbuch', () {
    final today = DateTime(2026, 12, 3);
    DateTime weeksAgo(int w) => today.subtract(Duration(days: 7 * w));

    test('Fälligkeit: Oft ab 3, Gelegentlich ab 8, Selten ab 12 Wochen', () {
      for (final (frequency, weeks) in [('Oft', 3), ('Gelegentlich', 8), ('Selten', 12)]) {
        final f = Friend(id: 1, frequency: frequency);
        expect(f.isDue(today), isTrue, reason: 'ohne Treffen immer fällig');
        f.lastMet = weeksAgo(weeks).add(const Duration(days: 1));
        expect(f.isDue(today), isFalse, reason: '$frequency einen Tag vorher');
        f.lastMet = weeksAgo(weeks);
        expect(f.isDue(today), isTrue, reason: '$frequency genau nach $weeks Wochen');
      }
    });

    test('Sortierung: nach Fälligkeit, bei Gleichstand Oft vor Gelegentlich vor Selten', () {
      final friends = [
        Friend(id: 1, name: 'Selten 10 Wochen', frequency: 'Selten', lastMet: weeksAgo(10)), // 10/12 = 0,83
        Friend(id: 2, name: 'Oft 4 Wochen', frequency: 'Oft', lastMet: weeksAgo(4)), // 28/21 = 1,33
        Friend(id: 3, name: 'Gelegentlich 2 Wochen', frequency: 'Gelegentlich', lastMet: weeksAgo(2)), // 0,25
        Friend(id: 4, name: 'Noch nie', frequency: 'Selten'), // ganz oben
        Friend(id: 5, name: 'Oft gleichauf', frequency: 'Oft', lastMet: weeksAgo(3)), // 1,0
        Friend(id: 6, name: 'Selten gleichauf', frequency: 'Selten', lastMet: weeksAgo(12)), // 1,0
      ];
      expect(sortFriends(friends, today).map((f) => f.name), [
        'Noch nie',
        'Oft 4 Wochen',
        'Oft gleichauf',
        'Selten gleichauf',
        'Selten 10 Wochen',
        'Gelegentlich 2 Wochen',
      ]);
    });

    test('Nächster Geburtstag um 9 Uhr', () {
      final f = Friend(id: 1, birthday: DateTime(1995, 12, 20));
      expect(f.nextBirthday(DateTime(2026, 12, 3)), DateTime(2026, 12, 20, 9)); // später im Jahr
      expect(f.nextBirthday(DateTime(2026, 12, 21)), DateTime(2027, 12, 20, 9)); // schon vorbei → nächstes Jahr
      expect(f.nextBirthday(DateTime(2026, 12, 20, 8)), DateTime(2026, 12, 20, 9)); // heute, noch vor 9 Uhr
      expect(f.nextBirthday(DateTime(2026, 12, 20, 10)), DateTime(2027, 12, 20, 9)); // heute, schon nach 9 Uhr
      expect(Friend(id: 2).nextBirthday(DateTime(2026, 12, 3)), isNull); // ohne Geburtstag
      final leap = Friend(id: 3, birthday: DateTime(2000, 2, 29));
      expect(leap.nextBirthday(DateTime(2027, 1, 1)), DateTime(2027, 2, 28, 9)); // kein Schaltjahr
      expect(leap.nextBirthday(DateTime(2028, 1, 1)), DateTime(2028, 2, 29, 9)); // Schaltjahr
    });

    test('Sommerzeit verschiebt den Abstand nicht', () {
      final f = Friend(id: 1, lastMet: DateTime(2026, 3, 28));
      expect(f.daysSinceMet(DateTime(2026, 3, 30, 0, 30)), 2);
    });

    test('SQLite: Freunde speichern, ändern, löschen', () async {
      SharedPreferences.setMockInitialValues({});
      final anna = Friend(id: 1, name: 'Anna', frequency: 'Oft');
      await EntryStore.saveFriend(anna);
      await EntryStore.saveFriend(Friend(id: 2, name: 'Ben'));
      await EntryStore.saveFriend(anna..likes = 'Kaffee'); // ersetzt, nicht doppelt
      final loaded = {for (final f in await EntryStore.loadFriends()) f.name: f};
      expect(loaded.keys.toSet(), {'Anna', 'Ben'});
      expect(loaded['Anna']!.likes, 'Kaffee');
      await EntryStore.deleteFriend(2);
      expect((await EntryStore.loadFriends()).map((f) => f.name), ['Anna']);
    });

    test('SQLite: Datenbank von Version 1 wird ohne Datenverlust erweitert', () async {
      SharedPreferences.setMockInitialValues({});
      final dir = Directory.systemTemp.createTempSync('innerweather_upgrade');
      final path = '${dir.path}/innerweather.db';
      addTearDown(() async {
        await EntryStore.close();
        EntryStore.pathOverride = inMemoryDatabasePath;
        dir.deleteSync(recursive: true);
      });
      // Alte Datenbank (Version 1, noch ohne Freunde) anlegen
      final old = await databaseFactory.openDatabase(path,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute('CREATE TABLE days (date TEXT PRIMARY KEY, mood INTEGER NOT NULL, '
                  'period INTEGER NOT NULL, data TEXT NOT NULL)');
              await db.execute('CREATE TABLE prayers (position INTEGER PRIMARY KEY, text TEXT NOT NULL)');
              await db.insert('days', {'date': '2026-12-01', 'mood': 3, 'period': 0, 'data': '{"mood":3}'});
            },
          ));
      await old.close();

      EntryStore.pathOverride = path;
      expect((await EntryStore.load())['2026-12-01']!.mood, 3); // alte Tage bleiben
      await EntryStore.saveFriend(Friend(id: 1, name: 'Anna'));
      expect((await EntryStore.loadFriends()).single.name, 'Anna');
    });
  });

  test('Wiederherstellen ist alles oder nichts', () async {
    SharedPreferences.setMockInitialValues({});
    await EntryStore.saveDay('2026-12-01', DayEntry()..mood = 2);
    await EntryStore.savePrayers(['Alt']);
    await EntryStore.saveFriend(Friend(id: 9, name: 'Alt'));
    // Zwei Freunde mit gleicher ID → Fehler mitten in der Transaktion
    await expectLater(
      EntryStore.replaceAll({'2027-01-01': DayEntry()},
          prayers: ['Neu'], friends: [Friend(id: 1, name: 'A'), Friend(id: 1, name: 'B')]),
      throwsA(anything),
    );
    expect((await EntryStore.load()).keys, ['2026-12-01']);
    expect(await EntryStore.loadPrayers(), ['Alt']);
    expect((await EntryStore.loadFriends()).single.name, 'Alt');
  });

  test('Speicherfehler: Warnung, Daten bleiben im Speicher, erneuter Versuch speichert', () async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:spiritual': true, 'innerweather:lang': 'de'});
    final state = AppState();
    await state.load();

    // Datenbank „kaputt“: ein Ordner statt einer Datei
    final broken = Directory.systemTemp.createTempSync('innerweather_broken');
    await EntryStore.close();
    EntryStore.pathOverride = broken.path;
    addTearDown(() async {
      state.dispose();
      await EntryStore.close();
      EntryStore.pathOverride = inMemoryDatabasePath;
      broken.deleteSync(recursive: true);
    });

    state.edit(() => state.entry.mood = 4);
    state.flush();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(state.saveError, isNotNull);
    expect(state.entries[state.dayKey]!.mood, 4); // nichts verloren

    // Speicher wieder verfügbar → erneuter Versuch klappt, Warnung verschwindet
    EntryStore.pathOverride = inMemoryDatabasePath;
    state.retryFailedWrites();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(state.saveError, isNull);
    expect((await EntryStore.load())[state.dayKey]!.mood, 4);
  });

  test('Sicherungs-Erinnerung: erst mit Daten, dann alle 30 Tage, „Später“ = Ruhe', () {
    final s = AppState();
    addTearDown(s.dispose);
    final now = DateTime(2026, 12, 3);
    expect(s.backupDue(now), isFalse, reason: 'noch nichts zu verlieren');
    s.entries = {for (var i = 1; i <= 7; i++) '2026-11-0$i': DayEntry()};
    expect(s.backupDue(now), isTrue, reason: 'noch nie gesichert');
    s.lastBackup = now.subtract(const Duration(days: 29));
    expect(s.backupDue(now), isFalse);
    s.lastBackup = now.subtract(const Duration(days: 30));
    expect(s.backupDue(now), isTrue);
    s.backupSnoozedUntil = now.add(const Duration(days: 1));
    expect(s.backupDue(now), isFalse, reason: '„Später“ gewählt');
    s
      ..entries = {}
      ..backupSnoozedUntil = null
      ..friends = [Friend(id: 1, name: 'Anna')];
    expect(s.backupDue(now), isTrue, reason: 'Freunde zählen auch');
  });

  test('Zyklus: Periodenbeginne, kurze Lücken, Ø Länge und nächster Beginn', () {
    DayEntry p(int strength) => DayEntry()..period = strength;
    expect(cycleInfo({'2026-09-01': DayEntry()..mood = 2}), isNull);
    final all = {
      '2026-09-01': p(2), '2026-09-02': p(3), '2026-09-03': p(1),
      '2026-09-29': p(2), '2026-09-30': p(2), '2026-10-02': p(1), // vergessener Tag: dieselbe Periode
      '2026-10-27': p(3), '2026-10-28': p(1), // über die Zeitumstellung am 25.10.
    };
    expect(periodStarts(all), [DateTime(2026, 9, 1), DateTime(2026, 9, 29), DateTime(2026, 10, 27)]);
    final c = cycleInfo(all)!;
    expect((c.lastStart, c.avgLength, c.cycles, c.nextStart), (DateTime(2026, 10, 27), 28, 2, DateTime(2026, 11, 24)));
    expect(periods(all)[1].end, DateTime(2026, 10, 2));
    expect(c.duration, 3, reason: 'Perioden mit 3, 4 und 2 Tagen');
    final one = cycleInfo({'2026-09-01': p(1)})!;
    expect((one.avgLength, one.nextStart), (null, null), reason: 'erst ab zwei Perioden');
  });

  test('logicalDay', () {
    expect(dateKey(logicalDay(DateTime(2026, 12, 3, 1, 30), 4)), '2026-12-02'); // nachts → Vortag
    expect(dateKey(logicalDay(DateTime(2026, 12, 3, 4, 0), 4)), '2026-12-03'); // ab 4 Uhr → neuer Tag
    expect(dateKey(logicalDay(DateTime(2026, 12, 3, 0, 10), 0)), '2026-12-03'); // Standard Mitternacht
    expect(dateKey(logicalDay(DateTime(2027, 1, 1, 2, 0), 4)), '2026-12-31'); // Jahreswechsel
  });

  test('Übersetzung und Datumsformat', () {
    lang = 'en';
    expect(t('Morgens'), 'Morning');
    expect(t('Unbekannt'), 'Unbekannt'); // ohne Übersetzung bleibt der Text
    expect(formatDay(DateTime(2026, 12, 2)), 'Wednesday, December 2');
    lang = 'de';
    expect(t('Morgens'), 'Morgens');
    expect(formatDay(DateTime(2026, 12, 2)), 'Mittwoch, 2. Dezember');
  });
}
