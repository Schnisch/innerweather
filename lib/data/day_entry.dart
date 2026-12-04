/// Eine Mahlzeit und ob sie satt gemacht hat.
class Meal {
  Meal(this.name, [this.full = '']);

  String name;
  String full; // '', 'Ja', 'Nein'

  factory Meal.fromJson(Map<String, dynamic> j) => Meal(j['name'] as String? ?? '', j['full'] as String? ?? '');

  Map<String, dynamic> toJson() => {'name': name, 'full': full};
}

/// Alle Angaben eines Tages.
class DayEntry {
  int mood = 0; // 0 = nicht erfasst, 1 (sehr gut) – 5 (schlecht)
  int period = 0; // 0 = keine Periode, 1–3 = Stärke
  String periodSymptoms = ''; // '', 'Ja', 'Nein'
  String periodNotes = ''; // welche Beschwerden (Freitext)
  String sleep = ''; // '', 'Gut', 'Geht so', 'Schlecht'
  List<Meal> meals = [];
  List<String> feelings = [];

  // Tageszeiten je Belastung (siehe symptomCategories)
  List<String> panic = [];
  List<String> stress = [];
  List<String> unrest = [];
  List<String> emotional = [];
  List<String> mental = [];

  /// Auslöser als freier Text je Belastung (Schlüssel aus symptomCategories).
  Map<String, String> triggerNotes = {};
  String gratitude = '';
  String bibleVerse = '';

  /// Geistliche Notizen (Schlüssel aus faithCategories).
  Map<String, String> faithNotes = {};

  DayEntry();

  /// Tageszeiten einer Belastung.
  List<String> timesFor(String key) => switch (key) {
        'panic' => panic,
        'stress' => stress,
        'unrest' => unrest,
        'emotional' => emotional,
        'mental' => mental,
        _ => const [],
      };

  /// Hat der Tag irgendeinen geistlichen Eintrag? (Kalender-Markierung)
  bool get hasFaith => bibleVerse.trim().isNotEmpty || faithNotes.values.any((v) => v.trim().isNotEmpty);

  factory DayEntry.fromJson(Map<String, dynamic> j) {
    List<String> list(String k) => List<String>.from(j[k] as List? ?? const []);
    Map<String, String> map(String k) => Map<String, String>.from(j[k] as Map? ?? const {});
    final e = DayEntry()
      ..mood = j['mood'] as int? ?? 0
      ..period = j['period'] as int? ?? 0
      ..periodSymptoms = j['periodSymptoms'] as String? ?? ''
      ..periodNotes = j['periodNotes'] as String? ?? ''
      ..sleep = j['sleep'] as String? ?? ''
      ..meals = [for (final m in j['meals'] as List? ?? const []) Meal.fromJson(m as Map<String, dynamic>)]
      ..feelings = list('feelings')
      ..panic = list('panic')
      ..stress = list('stress')
      ..unrest = list('unrest')
      ..emotional = list('emotional')
      ..mental = list('mental')
      ..triggerNotes = map('triggerNotes')
      ..gratitude = j['gratitude'] as String? ?? ''
      ..bibleVerse = j['bibleVerse'] as String? ?? ''
      ..faithNotes = map('faithNotes');
    // Altes Format (Ja/Nein + Tags nur bei Panik) übernehmen, damit nichts verloren geht
    final oldTriggers = list('triggers');
    if (oldTriggers.isNotEmpty && !e.triggerNotes.containsKey('panic')) {
      e.triggerNotes['panic'] = oldTriggers.join(', ');
    }
    return e;
  }

  Map<String, dynamic> toJson() => {
        'mood': mood,
        'period': period,
        'periodSymptoms': periodSymptoms,
        'periodNotes': periodNotes,
        'sleep': sleep,
        'meals': [for (final m in meals) m.toJson()],
        'feelings': feelings,
        'panic': panic,
        'stress': stress,
        'unrest': unrest,
        'emotional': emotional,
        'mental': mental,
        'triggerNotes': Map.of(triggerNotes),
        'gratitude': gratitude,
        'bibleVerse': bibleVerse,
        'faithNotes': Map.of(faithNotes),
      };

  /// Tiefe Kopie (Bearbeiten verändert den gespeicherten Tag erst beim Speichern).
  DayEntry copy() => DayEntry.fromJson(toJson());
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Schlüssel eines Tages, z. B. „2026-12-01“.
String dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// Der Tag, zu dem [now] zählt, wenn ein Tag um [startHour] Uhr beginnt
/// (z. B. 01:30 bei Tagesbeginn 4 Uhr → Vortag).
DateTime logicalDay(DateTime now, int startHour) =>
    DateTime(now.year, now.month, now.hour < startHour ? now.day - 1 : now.day);
