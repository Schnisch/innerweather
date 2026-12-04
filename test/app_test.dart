import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:innerweather/data/day_entry.dart';
import 'package:innerweather/data/entry_store.dart';
import 'package:innerweather/data/friend.dart';
import 'package:innerweather/l10n/strings.dart';
import 'package:innerweather/ui/widgets/cards.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  useTestDatabase();

  testWidgets('Änderungen werden automatisch gespeichert', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('Periode'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pump(const Duration(milliseconds: 600)); // Speicher-Verzögerung abwarten
    expect((await db(tester, EntryStore.load))[dateKey(DateTime.now())]?.mood, 1);

    // Wechsel in den Kalender zeigt den Stand sofort, ohne Wartezeit
    await tester.tap(find.text('3'));
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect((await db(tester, EntryStore.load))[dateKey(DateTime.now())]?.mood, 3);
  });

  testWidgets('Tagesbeginn verschiebt den aktuellen Tag', (tester) async {
    final now = DateTime.now();
    final yesterday = dateKey(DateTime(now.year, now.month, now.day - 1));
    // Tag beginnt erst um 23 Uhr → (fast) immer zählt „jetzt“ zum Vortag
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'frau',
      'innerweather:lang': 'de',
      'innerweather:dayStart': 23,
      'innerweather:spiritual': true,
    });
    if (now.hour >= 23) return; // in der letzten Stunde des Tages nicht aussagekräftig
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pump(const Duration(milliseconds: 600));
    expect((await db(tester, EntryStore.load))[yesterday]?.mood, 2);
  });

  testWidgets('Karten sind in Körperlich und Seelisch eingeteilt', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    double y(String text) => tester.getTopLeft(find.text(text)).dy;

    final body = y('Körperlich'), mind = y('Seelisch');
    expect(body, lessThan(mind));
    for (final card in ['Periode', 'Wie habe ich geschlafen?', 'Was habe ich gegessen?']) {
      expect(y(card), inExclusiveRange(body, mind), reason: card);
    }
    for (final card in ['Welche Gefühle hatte ich?', 'Panik gehabt?', 'Innere Unruhe', 'Dafür bin ich heute dankbar']) {
      expect(y(card), greaterThan(mind), reason: card);
    }
  });

  testWidgets('Auslöser-Feld erscheint erst nach Auswahl einer Tageszeit', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    Finder inCard(String title, Finder f) =>
        find.descendant(of: find.ancestor(of: find.text(title), matching: find.byType(CheckinCard)), matching: f);

    expect(find.text('Gab es einen Auslöser?'), findsNothing);
    await tester.tap(inCard('Innere Unruhe', find.text('Abends')));
    await tester.pumpAndSettle();
    expect(inCard('Innere Unruhe', find.text('Gab es einen Auslöser?')), findsOneWidget);
    expect(find.text('Gab es einen Auslöser?'), findsOneWidget); // nur bei dieser Karte

    await tester.enterText(inCard('Innere Unruhe', find.byType(TextField)), 'Streit');
    await tester.pump(const Duration(milliseconds: 600));
    expect((await db(tester, EntryStore.load))[dateKey(DateTime.now())]!.triggerNotes, {'unrest': 'Streit'});

    // Abwählen blendet die Frage aus, der Text bleibt gespeichert
    await tester.tap(inCard('Innere Unruhe', find.text('Abends')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Gab es einen Auslöser?'), findsNothing);
    expect((await db(tester, EntryStore.load))[dateKey(DateTime.now())]!.triggerNotes['unrest'], 'Streit');
  });

  testWidgets('Geistlich: Bibelstelle pro Tag, Gebetsanliegen bleiben bis zum Rausnehmen', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    // Eigener Tab zwischen Heute und Kalender, nicht mehr auf „Heute“
    expect(find.text('Bibelstelle des Tages'), findsNothing);
    final x = [
      for (final l in ['Heute', 'Glaube', 'Kalender']) tester.getCenter(find.text(l)).dx
    ];
    expect(x[0] < x[1] && x[1] < x[2], isTrue);
    await tester.tap(find.text('Glaube'));
    await tester.pumpAndSettle();
    expect(find.text('Geistliches Leben'), findsOneWidget);
    final list = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(find.text('Gebetsanliegen'), 300, scrollable: list);
    await tester.enterText(find.widgetWithText(TextField, 'z. B. Psalm 23,1'), 'Psalm 23,1');
    await tester.enterText(find.widgetWithText(TextField, 'Anliegen hinzufügen'), 'Für Mama');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.widgetWithText(TextField, 'Anliegen hinzufügen'), 'Neue Arbeit');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 600));

    expect(await db(tester, EntryStore.loadPrayers), ['Für Mama', 'Neue Arbeit']);
    expect((await db(tester, EntryStore.load))[dateKey(DateTime.now())]!.bibleVerse, 'Psalm 23,1');

    // Neustart: Anliegen sind noch da, eins wird rausgenommen
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Glaube'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Für Mama'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Neue Arbeit'), findsOneWidget);
    await tester.tap(find.byTooltip('Rausnehmen: Für Mama'));
    await tester.pumpAndSettle();
    expect(find.text('Für Mama'), findsNothing);
    expect(await db(tester, EntryStore.loadPrayers), ['Neue Arbeit']);
  });

  testWidgets('Geistlich in den Einstellungen umschalten; Bibelstelle im Kalender', (tester) async {
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'mann',
      'innerweather:lang': 'de',
      'innerweather:spiritual': false,
      'innerweather:entries': jsonEncode({
        dateKey(DateTime.now()): (DayEntry()..bibleVerse = 'Psalm 23,1').toJson(),
      }),
    });
    await pumpApp(tester);
    await tester.pumpAndSettle();

    // Aus: kein Tab, keine Markierung im Kalender
    expect(find.text('Glaube'), findsNothing);
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.auto_stories), findsNothing);

    // In den Einstellungen einschalten
    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    // Erster Schalter im Blatt ist „Geistliches Leben“ (steht vor der Erinnerung)
    await tester.tap(find.descendant(
        of: find.ancestor(of: find.text('Geistliches Leben'), matching: find.byType(Row)).first,
        matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    expect(await db(tester, EntryStore.loadSpiritual), isTrue);
    Navigator.of(tester.element(find.text('Einstellungen'))).pop();
    await tester.pumpAndSettle();

    // An: Tab da, Bibelstelle im Kalender markiert (Tag + Legende)
    expect(find.text('Glaube'), findsOneWidget);
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.auto_stories), findsNWidgets(2));
    expect(find.text('Glaube'), findsNWidgets(2)); // Tab + Legende
  });

  testWidgets('Tipp auf Kalendertag zeigt alle Einträge des Tages', (tester) async {
    final today = dateKey(DateTime.now());
    final day = DayEntry()
      ..mood = 2
      ..sleep = 'Geht so'
      ..feelings = ['Ruhig']
      ..meals = [Meal('Pasta', 'Ja')]
      ..unrest = ['Abends', 'Morgens']
      ..triggerNotes = {'unrest': 'Streit'}
      ..gratitude = 'Sonne'
      ..bibleVerse = 'Psalm 23,1';
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'mann',
      'innerweather:lang': 'de',
      'innerweather:spiritual': true,
      'innerweather:entries': jsonEncode({today: day.toJson()}),
    });
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('day-$today')));
    await tester.pumpAndSettle();
    for (final text in [
      'Gut (2/5)',
      'Geht so',
      'Ruhig',
      'Pasta · satt',
      'Morgens, Abends${String.fromCharCode(10)}Auslöser: Streit', // feste Reihenfolge der Tageszeiten
      'Sonne',
      'Psalm 23,1',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Periode'), findsNothing); // Mann: keine Periode

    // Leerer Tag
    Navigator.of(tester.element(find.text('Sonne'))).pop();
    await tester.pumpAndSettle();
    final other = DateTime.now().day == 1 ? 2 : 1;
    final otherKey = dateKey(DateTime(DateTime.now().year, DateTime.now().month, other));
    await tester.tap(find.byKey(ValueKey('day-$otherKey')));
    await tester.pumpAndSettle();
    expect(find.text('Kein Eintrag an diesem Tag.'), findsOneWidget);
  });

  testWidgets('Periodenbeschwerden: Textfeld erst nach „Ja“', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:lang': 'de', 'innerweather:spiritual': false});
    await pumpApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mittel'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Welche Beschwerden?'), findsNothing);
    await tester.tap(find.text('Ja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Welche Beschwerden?'), 'Bauchkrämpfe');
    await tester.pump(const Duration(milliseconds: 600));

    final day = (await db(tester, EntryStore.load))[dateKey(DateTime.now())]!;
    expect((day.period, day.periodSymptoms, day.periodNotes), (2, 'Ja', 'Bauchkrämpfe'));

    // Im Tagesblatt des Kalenders sichtbar
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('day-${dateKey(DateTime.now())}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bauchkrämpfe'), findsOneWidget);
  });

  testWidgets('Kalender läuft auf schmalem Handy nicht über (alle Markierungen)', (tester) async {
    final today = dateKey(DateTime.now());
    final full = DayEntry()
      ..mood = 3
      ..period = 3
      ..panic = ['Abends']
      ..bibleVerse = 'Psalm 23';
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'frau',
      'innerweather:lang': 'de',
      'innerweather:spiritual': true,
      'innerweather:entries': jsonEncode({today: full.toJson()}),
    });
    await pumpApp(tester, size: const Size(320, 2400)); // kleinstes übliches Handy
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // ein Overflow würde hier als Fehler auftauchen
    expect(find.byIcon(Icons.water_drop), findsWidgets);
  });

  testWidgets('Glaube: Gewirkt, Wichtig, Reflexion, Gebet pro Tag', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Glaube'));
    await tester.pumpAndSettle();

    final texts = {
      'Wo hast du Gott heute erlebt?': 'Im Gespräch mit Anna',
      'Das Wichtigste heute …': 'Familie',
      'Was hat dich bewegt? Was nimmst du mit?': 'Mehr Geduld',
      'Herr, …': 'Herr, danke für heute.',
    };
    for (final MapEntry(key: hint, value: text) in texts.entries) {
      final field = find.widgetWithText(TextField, hint);
      await tester.scrollUntilVisible(field, 200, scrollable: find.byType(Scrollable).first);
      await tester.enterText(field, text);
    }
    await tester.pump(const Duration(milliseconds: 600));

    final day = (await db(tester, EntryStore.load))[dateKey(DateTime.now())]!;
    expect(day.faithNotes, {
      'godAtWork': 'Im Gespräch mit Anna',
      'important': 'Familie',
      'reflection': 'Mehr Geduld',
      'prayer': 'Herr, danke für heute.',
    });
    expect(day.hasFaith, isTrue); // auch ohne Bibelstelle

    // Kalender: markiert und im Tagesblatt mit Überschriften
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.auto_stories), findsNWidgets(2)); // Tag + Legende
    await tester.tap(find.byKey(ValueKey('day-${dateKey(DateTime.now())}')));
    await tester.pumpAndSettle();
    expect(find.text('Wie hat Gott heute in deinem Leben gewirkt?'), findsOneWidget);
    expect(find.text('Herr, danke für heute.'), findsOneWidget);
  });

  testWidgets('Kalender: keine Panik mehr, Wochen- und Monatsübersicht', (tester) async {
    final now = DateTime.now();
    final today = dateKey(now);
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'frau',
      'innerweather:lang': 'de',
      'innerweather:spiritual': true,
      'innerweather:entries': jsonEncode({
        today: (DayEntry()
              ..mood = 2
              ..panic = ['Abends']
              ..triggerNotes = {'panic': 'Volle Bahn'}
              ..gratitude = 'Sonne')
            .toJson(),
      }),
    });
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();

    expect(find.text('Panik'), findsNothing); // keine Legende
    expect(find.text('Tage mit Panik'), findsNothing);

    await tester.tap(find.text('Wochenübersicht'));
    await tester.pumpAndSettle();
    expect(find.text('Eingetragene Tage'), findsOneWidget);
    expect(find.text('1 von 7'), findsOneWidget);
    expect(find.text('Ø 2,0 / 5'), findsOneWidget);
    expect(find.textContaining('1 Tag · meist abends'), findsOneWidget); // Panik im Blatt zusammengefasst
    expect(find.textContaining('Volle Bahn'), findsOneWidget);
    expect(find.text('• Sonne'), findsOneWidget);
    Navigator.of(tester.element(find.text('Eingetragene Tage'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Monatsübersicht'));
    await tester.pumpAndSettle();
    expect(find.text('${monthName(now.month)} ${now.year}'), findsWidgets);
    expect(find.text('1 von ${DateTime(now.year, now.month + 1, 0).day}'), findsOneWidget);
  });

  testWidgets('Einstellungen zeigen die Datensicherung', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': false});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Datensicherung'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Exportieren'), findsOneWidget);
    // Geburtstags-Erinnerung ist voreingestellt aus
    final birthdaySwitch = find.descendant(
        of: find.ancestor(of: find.text('Geburtstags-Erinnerung'), matching: find.byType(Row)).first,
        matching: find.byType(Switch));
    expect(tester.widget<Switch>(birthdaySwitch).value, isFalse);
    expect(find.text('Wiederherstellen'), findsOneWidget);
  });

  testWidgets('Gefühle, Mahlzeiten und Dankbarkeit speichern', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).first;

    // Gefühl als Tag
    await tester.enterText(find.widgetWithText(TextField, 'Gefühl hinzufügen'), 'Ruhig');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Ruhig'), findsOneWidget);

    // Mahlzeiten sind zugeklappt, bis man draufTippt
    expect(find.widgetWithText(TextField, 'Mahlzeit hinzufügen'), findsNothing);
    await tester.scrollUntilVisible(find.text('Was habe ich gegessen?'), 200, scrollable: list);
    await tester.tap(find.text('Was habe ich gegessen?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Mahlzeit hinzufügen'), 'Pasta');
    await tester.tap(find.byTooltip('Mahlzeit hinzufügen'));
    await tester.pumpAndSettle();
    expect(find.text('Pasta'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.ancestor(of: find.text('Pasta'), matching: find.byType(Row)).first, matching: find.text('Ja')));
    await tester.pumpAndSettle();

    // Dankbarkeit
    await tester.scrollUntilVisible(find.text('Dafür bin ich heute dankbar'), 300, scrollable: list);
    await tester.enterText(find.widgetWithText(TextField, 'Schreib etwas auf …'), 'Gutes Wetter');
    await tester.pump(const Duration(milliseconds: 600)); // automatisch gespeichert

    final day = (await db(tester, EntryStore.load))[dateKey(DateTime.now())]!;
    expect(day.feelings, ['Ruhig']);
    expect(day.meals.single.toJson(), {'name': 'Pasta', 'full': 'Ja'});
    expect(day.gratitude, 'Gutes Wetter');
  });

  testWidgets('Erster Start: Mann gewählt blendet Periode aus', (tester) async {
    SharedPreferences.setMockInitialValues({'innerweather:lang': 'de'});
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Wer bist du?'), findsOneWidget);
    expect(find.text('Sicherung wiederherstellen'), findsOneWidget); // nach Neuinstallation direkt wiederherstellen
    await tester.tap(find.text('Mann'));
    await tester.pumpAndSettle();

    // Schritt 2: Geistliches Leben – „Nein“ blendet den Tab „Glaube“ aus
    expect(find.text('Möchtest du auch deinen Glauben festhalten?'), findsOneWidget);
    expect(find.text('Sicherung wiederherstellen'), findsNothing); // nur auf dem ersten Bildschirm
    await tester.tap(find.text('Nein, danke'));
    await tester.pumpAndSettle();
    expect(await db(tester, EntryStore.loadSpiritual), isFalse);

    // Schritt 3: Erinnerung (Aktivieren braucht native Plugins, daher hier überspringen)
    expect(find.text('Wann möchtest du erinnert werden?'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    await tester.tap(find.text('Überspringen'));
    await tester.pumpAndSettle();
    expect(await db(tester, EntryStore.loadReminder), isNull);
    expect(find.text('Glaube'), findsNothing);

    expect(find.text('Wie geht es dir heute?'), findsOneWidget);
    expect(find.text('Periode'), findsNothing);
    expect(await db(tester, EntryStore.loadGender), 'mann');

    // Später in den Einstellungen wieder auf Frau wechseln
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Frau'));
    await tester.pumpAndSettle();
    expect(find.text('Periode'), findsOneWidget);
    expect(await db(tester, EntryStore.loadGender), 'frau');
  });

  testWidgets('Sprache auf Englisch umstellen', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'frau', 'innerweather:lang': 'de', 'innerweather:spiritual': true});
    await pumpApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('Wie geht es dir heute?'), findsOneWidget);

    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget); // Blatt selbst übersetzt
    expect(find.text('How are you today?'), findsOneWidget);
    expect(find.text('Period'), findsOneWidget);
    expect(await db(tester, EntryStore.loadLang), 'en');
  });

  testWidgets('Freundesbuch: anlegen, sortiert und markiert anzeigen, heute getroffen', (tester) async {
    final today = DateTime.now();
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': false});
    await tester.runAsync(() async {
      // Ben: Gelegentlich, vor 2 Wochen getroffen → nicht fällig
      await EntryStore.saveFriend(
          Friend(id: 1, name: 'Ben', frequency: 'Gelegentlich', lastMet: today.subtract(const Duration(days: 14))));
    });
    await pumpApp(tester);
    await tester.tap(find.text('Freunde'));
    await tester.pumpAndSettle();
    expect(find.text('Treffen fällig'), findsNothing);

    // Anna anlegen: Name, Oft, Vorlieben; Speichern erst mit Namen möglich
    await tester.tap(find.text('Freund hinzufügen'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Speichern')).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Anna');
    await tester.tap(find.text('Oft'));
    await tester.enterText(find.widgetWithText(TextField, 'z. B. Lieblingsessen, Hobbys, Geschenkideen …'), 'Kaffee');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    // Anna hat noch kein Treffen → fällig und oben
    expect(find.text('Treffen fällig'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Anna')).dy, lessThan(tester.getTopLeft(find.text('Ben')).dy));
    expect(find.text('Kaffee'), findsOneWidget);

    // „Heute getroffen“ bei Anna → nicht mehr fällig, jetzt unter Ben
    await tester.tap(find.descendant(
        of: find.ancestor(of: find.text('Anna'), matching: find.byType(InkWell)).first,
        matching: find.text('Heute getroffen')));
    await tester.pumpAndSettle();
    expect(find.text('Treffen fällig'), findsNothing);
    expect(find.text('Letztes Treffen: heute'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Ben')).dy, lessThan(tester.getTopLeft(find.text('Anna')).dy));

    final saved = {for (final f in await db(tester, EntryStore.loadFriends)) f.name: f};
    expect(saved['Anna']!.frequency, 'Oft');
    expect(saved['Anna']!.daysSinceMet(today), 0);
    expect(saved['Anna']!.likes, 'Kaffee');
  });

  testWidgets('Sicherungs-Erinnerung auf „Heute“, „Später“ blendet sie aus', (tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'mann',
      'innerweather:lang': 'de',
      'innerweather:spiritual': false,
      'innerweather:entries': jsonEncode({
        for (var i = 1; i <= 7; i++) dateKey(now.subtract(Duration(days: i))): (DayEntry()..mood = 3).toJson(),
      }),
    });
    await pumpApp(tester);
    expect(find.text('Zeit für eine Sicherung'), findsOneWidget);
    expect(find.text('Jetzt sichern'), findsOneWidget);
    await tester.tap(find.text('Später'));
    await settleDb(tester);
    await tester.pumpAndSettle();
    expect(find.text('Zeit für eine Sicherung'), findsNothing);
  });

  testWidgets('Datenschutzerklärung in den Einstellungen', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'innerweather:gender': 'mann', 'innerweather:lang': 'de', 'innerweather:spiritual': false});
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Datenschutzerklärung'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Datenschutzerklärung'));
    await tester.pumpAndSettle();
    expect(find.text('Kurz gesagt'), findsOneWidget);
    expect(find.textContaining('keinen Internetzugriff'), findsWidgets);
  });

  testWidgets('Kalender „Nur Periode“ zeigt Zyklus statt Stimmung', (tester) async {
    final now = DateTime.now();
    String ago(int days) => dateKey(DateTime(now.year, now.month, now.day - days));
    SharedPreferences.setMockInitialValues({
      'innerweather:gender': 'frau',
      'innerweather:lang': 'de',
      'innerweather:spiritual': false,
      'innerweather:entries': jsonEncode({
        ago(30): (DayEntry()..period = 2).toJson(),
        ago(2): (DayEntry()..period = 3).toJson(),
        ago(1): (DayEntry()..mood = 3).toJson(),
      }),
    });
    await pumpApp(tester);
    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text('Okay'), findsOneWidget); // Stimmungs-Legende
    expect(find.text('Ø Zyklus'), findsNothing);

    await tester.tap(find.text('Nur Periode'));
    await tester.pumpAndSettle();
    expect(find.text('Okay'), findsNothing);
    expect(find.text('Stark'), findsOneWidget); // Legende nach Stärke
    expect(find.text('Ø Zyklus'), findsOneWidget);
    expect(find.text('28 Tage', findRichText: true), findsOneWidget);
    expect(find.textContaining('Nächste Periode etwa am'), findsOneWidget);
    expect(find.text('Erwartet'), findsOneWidget);
    // Erwarteter Beginn: 28 Tage nach dem letzten (ggf. erst im nächsten Monat)
    final next = DateTime(now.year, now.month, now.day - 2 + 28);
    if (next.month != now.month) {
      await tester.tap(find.byTooltip('Nächster Monat'));
      await tester.pumpAndSettle();
    }
    expect(find.bySemanticsLabel(RegExp('^${next.day}\\..*Periode erwartet')), findsOneWidget);

    await tester.tap(find.text('Alles'));
    await tester.pumpAndSettle();
    expect(find.text('Ø Stimmung'), findsOneWidget);
  });
}
