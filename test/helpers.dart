import 'package:flutter_test/flutter_test.dart';
import 'package:innerweather/data/entry_store.dart';
import 'package:innerweather/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Echte SQLite-Datenbank im Arbeitsspeicher, für jeden Test frisch.
void useTestDatabase() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    EntryStore.pathOverride = inMemoryDatabasePath;
  });
  setUp(EntryStore.close);
}

/// Startet die App in einem hohen Testfenster, damit alle Karten der Liste gebaut werden
/// (ListView baut nur Sichtbares).
Future<void> pumpApp(WidgetTester tester, {Size size = const Size(800, 3000)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // SQLite mit echter Zeit öffnen; in der simulierten Zeit von Widget-Tests würde das nie fertig
  await tester.runAsync(EntryStore.load);
  await tester.pumpWidget(const InnerweatherApp());
  await settleDb(tester);
}

/// Lässt kurz echte Zeit laufen, damit Datenbank-Zugriffe der App fertig werden, und zeichnet neu.
Future<void> settleDb(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pump();
}

/// Datenbank-Abfrage aus einem Widget-Test heraus (mit echter Zeit, nach ausstehenden Schreibvorgängen).
Future<T> db<T>(WidgetTester tester, Future<T> Function() query) async {
  await settleDb(tester);
  return (await tester.runAsync(query)) as T;
}
