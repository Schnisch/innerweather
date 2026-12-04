import 'categories.dart';
import 'day_entry.dart';

/// Zusammenfassung eines Zeitraums (Woche oder Monat) für die Übersichten im Kalender.
class Summary {
  Summary(this.entries, this.totalDays);

  /// Tage im Zeitraum, für die es einen Eintrag gibt.
  final List<DayEntry> entries;
  final int totalDays;

  int get days => entries.length;

  double? get avgMood {
    final moods = [
      for (final e in entries)
        if (e.mood > 0) e.mood
    ];
    return moods.isEmpty ? null : moods.reduce((a, b) => a + b) / moods.length;
  }

  /// Stimmung 1–5 → Anzahl Tage (nur vorkommende).
  Map<int, int> get moodCounts => _counts([
        for (final e in entries)
          if (e.mood > 0) e.mood
      ]);

  Map<String, int> get sleep => _counts([
        for (final e in entries)
          if (e.sleep.isNotEmpty) e.sleep
      ]);

  /// Häufigste Gefühle, absteigend.
  List<MapEntry<String, int>> get topFeelings =>
      (_counts([for (final e in entries) ...e.feelings]).entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(5)
          .toList();

  /// Anzahl Tage mit mindestens einer Tageszeit in der Kategorie ([DayEntry.triggerKeys]).
  int symptomDays(String key) => entries.where((e) => e.timesFor(key).isNotEmpty).length;

  /// Am häufigsten gewählte Tageszeit der Kategorie (bei Gleichstand die frühere).
  String? commonTime(String key) {
    final counts = _counts([for (final e in entries) ...e.timesFor(key)]);
    if (counts.isEmpty) return null;
    return times.reduce((a, b) => (counts[b] ?? 0) > (counts[a] ?? 0) ? b : a);
  }

  /// Alle Auslöser-Texte der Kategorie, ohne Doppelte.
  List<String> triggers(String key) => {
        for (final e in entries)
          if ((e.triggerNotes[key] ?? '').trim().isNotEmpty) e.triggerNotes[key]!.trim()
      }.toList();

  int get meals => entries.fold(0, (sum, e) => sum + e.meals.length);
  int get mealsFull => entries.fold(0, (sum, e) => sum + e.meals.where((m) => m.full == 'Ja').length);

  int get periodDays => entries.where((e) => e.period > 0).length;
  double? get avgPeriod {
    final p = [
      for (final e in entries)
        if (e.period > 0) e.period
    ];
    return p.isEmpty ? null : p.reduce((a, b) => a + b) / p.length;
  }

  int get periodSymptomDays => entries.where((e) => e.period > 0 && e.periodSymptoms == 'Ja').length;

  List<String> get gratitude => [
        for (final e in entries)
          if (e.gratitude.trim().isNotEmpty) e.gratitude.trim()
      ];
  List<String> get bibleVerses => [
        for (final e in entries)
          if (e.bibleVerse.trim().isNotEmpty) e.bibleVerse.trim()
      ];
  int get faithDays => entries.where((e) => e.hasFaith).length;

  static Map<T, int> _counts<T>(Iterable<T> items) {
    final m = <T, int>{};
    for (final i in items) {
      m[i] = (m[i] ?? 0) + 1;
    }
    return m;
  }
}

/// Fasst alle Einträge von [from] bis [to] (jeweils einschließlich) zusammen.
Summary summarize(Map<String, DayEntry> all, DateTime from, DateTime to) {
  final found = <DayEntry>[];
  var total = 0;
  for (var d = DateTime(from.year, from.month, from.day); !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1)) {
    total++;
    final e = all[dateKey(d)];
    if (e != null) found.add(e);
  }
  return Summary(found, total);
}

/// Jede Periode als erster und letzter Tag, aufsteigend. Eine Lücke von bis zu 3 Tagen (z. B. vergessener Eintrag)
/// zählt noch zur selben Periode.
List<({DateTime start, DateTime end})> periods(Map<String, DayEntry> all) {
  final days = [
    for (final MapEntry(:key, :value) in all.entries)
      if (value.period > 0) DateTime.parse(key)
  ]..sort();
  final result = <({DateTime start, DateTime end})>[];
  for (final d in days) {
    if (result.isNotEmpty && _daysBetween(result.last.end, d) <= 3) {
      result.last = (start: result.last.start, end: d);
    } else {
      result.add((start: d, end: d));
    }
  }
  return result;
}

List<DateTime> periodStarts(Map<String, DayEntry> all) => [for (final p in periods(all)) p.start];

/// Zyklus aus den Perioden: Ø Länge der letzten (bis zu 6) Zyklen, daraus der erwartete nächste Beginn, und die
/// Ø Dauer einer Periode (für die erwarteten Tage im Kalender).
/// `null`, solange keine Periode eingetragen ist; Länge und nächster Beginn erst ab zwei Perioden.
({DateTime lastStart, int? avgLength, int cycles, DateTime? nextStart, int duration})? cycleInfo(
    Map<String, DayEntry> all) {
  final ps = periods(all);
  if (ps.isEmpty) return null;
  final recent = ps.reversed.take(6);
  final duration =
      (recent.map((p) => _daysBetween(p.start, p.end) + 1).reduce((a, b) => a + b) / recent.length).round();
  final lengths = [for (var i = 1; i < ps.length; i++) _daysBetween(ps[i - 1].start, ps[i].start)].reversed.take(6);
  final last = ps.last.start;
  if (lengths.isEmpty) return (lastStart: last, avgLength: null, cycles: 0, nextStart: null, duration: duration);
  final avg = (lengths.reduce((a, b) => a + b) / lengths.length).round();
  return (
    lastStart: last,
    avgLength: avg,
    cycles: lengths.length,
    nextStart: DateTime(last.year, last.month, last.day + avg),
    duration: duration,
  );
}

// Gerundet, damit Sommer-/Winterzeit (23/25 Stunden) nicht einen Tag verschluckt.
int _daysBetween(DateTime a, DateTime b) => (b.difference(a).inHours / 24).round();
