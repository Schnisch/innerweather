import 'day_entry.dart';

/// Wie oft man eine Person sehen möchte (deutsche Texte = gespeicherte Werte), wichtigste zuerst.
const frequencies = ['Oft', 'Gelegentlich', 'Selten'];

/// Abstand in Tagen, ab dem ein Treffen fällig ist.
const frequencyIntervals = {'Oft': 21, 'Gelegentlich': 56, 'Selten': 84};

/// Ein Eintrag im Freundesbuch.
class Friend {
  Friend({
    required this.id,
    this.name = '',
    this.frequency = 'Gelegentlich',
    this.lastMet,
    this.birthday,
    this.likes = '',
  });

  /// Neuer Eintrag mit eindeutiger ID (ohne Datenbank-Rundweg, damit Speichern nicht warten muss).
  Friend.create() : this(id: DateTime.now().microsecondsSinceEpoch);

  final int id;
  String name;
  String frequency;
  DateTime? lastMet;
  DateTime? birthday;
  String likes;

  int get intervalDays => frequencyIntervals[frequency] ?? frequencyIntervals['Gelegentlich']!;

  /// Ganze Tage seit dem letzten Treffen, null = noch keins eingetragen.
  int? daysSinceMet(DateTime today) {
    final last = lastMet;
    if (last == null) return null;
    // UTC, damit Sommer-/Winterzeit keine Stunde „verschluckt“
    return DateTime.utc(today.year, today.month, today.day)
        .difference(DateTime.utc(last.year, last.month, last.day))
        .inDays;
  }

  /// Fällig, wenn der Abstand erreicht ist oder noch nie ein Treffen eingetragen wurde.
  bool isDue(DateTime today) {
    final days = daysSinceMet(today);
    return days == null || days >= intervalDays;
  }

  /// Wie weit die Person „dran“ ist: Abstand im Verhältnis zur Einstufung (1,0 = gerade fällig).
  double dueRatio(DateTime today) {
    final days = daysSinceMet(today);
    return days == null ? double.infinity : days / intervalDays;
  }

  /// Nächster Geburtstag um [hour] Uhr ab [now] (heute, falls die Uhrzeit noch bevorsteht).
  /// Am 29. Februar Geborene werden in Nicht-Schaltjahren am 28. Februar erinnert.
  DateTime? nextBirthday(DateTime now, {int hour = 9}) {
    final b = birthday;
    if (b == null) return null;
    DateTime inYear(int year) {
      final leapDayMissing = b.month == 2 && b.day == 29 && DateTime(year, 2, 29).month != 2;
      return DateTime(year, b.month, leapDayMissing ? 28 : b.day, hour);
    }

    final thisYear = inYear(now.year);
    return thisYear.isAfter(now) ? thisYear : inYear(now.year + 1);
  }

  factory Friend.fromJson(Map<String, dynamic> j) {
    DateTime? date(String k) => j[k] == null ? null : DateTime.tryParse(j[k] as String);
    final frequency = j['frequency'] as String?;
    return Friend(
      id: j['id'] as int? ?? DateTime.now().microsecondsSinceEpoch,
      name: j['name'] as String? ?? '',
      frequency: frequencies.contains(frequency) ? frequency! : 'Gelegentlich',
      lastMet: date('lastMet'),
      birthday: date('birthday'),
      likes: j['likes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'frequency': frequency,
        'lastMet': lastMet == null ? null : dateKey(lastMet!),
        'birthday': birthday == null ? null : dateKey(birthday!),
        'likes': likes,
      };

  Friend copy() => Friend.fromJson(toJson());
}

/// Reihenfolge im Freundesbuch: zuerst nach Fälligkeit (Abstand im Verhältnis zur Einstufung),
/// bei Gleichstand Oft vor Gelegentlich vor Selten, dann alphabetisch.
List<Friend> sortFriends(Iterable<Friend> friends, DateTime today) => [...friends]..sort((a, b) {
    final due = b.dueRatio(today).compareTo(a.dueRatio(today));
    if (due != 0) return due;
    final rank = frequencies.indexOf(a.frequency).compareTo(frequencies.indexOf(b.frequency));
    if (rank != 0) return rank;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
