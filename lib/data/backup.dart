import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'day_entry.dart';
import 'friend.dart';

/// Inhalt einer Sicherungsdatei (manueller Export/Import).
typedef Backup = ({
  Map<String, DayEntry> entries,
  List<String> prayers,
  List<Friend> friends,
  String? gender,
  bool? spiritual,
  String? lang,
  int dayStart,
});

const backupFormat = 'innerweather-backup';

/// Erzeugt den Text der Sicherungsdatei (JSON, menschenlesbar eingerückt).
String exportBackup(Backup b, {DateTime? now}) => const JsonEncoder.withIndent('  ').convert({
      'format': backupFormat,
      'version': 1,
      'exportedAt': (now ?? DateTime.now()).toIso8601String(),
      'settings': {
        'gender': b.gender,
        'spiritual': b.spiritual,
        'lang': b.lang,
        'dayStart': b.dayStart,
      },
      'prayers': b.prayers,
      'friends': [for (final f in b.friends) f.toJson()],
      'entries': b.entries.map((k, v) => MapEntry(k, v.toJson())),
    });

/// Liest eine Sicherungsdatei. Wirft [FormatException], wenn es keine gültige Innerweather-Sicherung ist.
Backup parseBackup(String text) {
  final Object? data;
  try {
    data = jsonDecode(text);
  } on FormatException {
    throw const FormatException('Keine gültige Sicherungsdatei.');
  }
  if (data is! Map<String, dynamic> || data['format'] != backupFormat) {
    throw const FormatException('Keine Innerweather-Sicherung.');
  }
  try {
    final settings = data['settings'] as Map<String, dynamic>? ?? const {};
    final entries = data['entries'] as Map<String, dynamic>? ?? const {};
    final gender = settings['gender'] as String?;
    final lang = settings['lang'] as String?;
    final dayStart = settings['dayStart'] as int? ?? 0;
    return (
      entries: {
        for (final MapEntry(:key, :value) in entries.entries)
          // Nur gültige Datumsschlüssel übernehmen (yyyy-mm-dd)
          if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) key: DayEntry.fromJson(value as Map<String, dynamic>),
      },
      prayers: List<String>.from(data['prayers'] as List? ?? const []),
      friends: [for (final f in data['friends'] as List? ?? const []) Friend.fromJson(f as Map<String, dynamic>)],
      gender: gender == 'frau' || gender == 'mann' ? gender : null,
      spiritual: settings['spiritual'] as bool?,
      lang: lang == 'de' || lang == 'en' ? lang : null,
      dayStart: dayStart >= 0 && dayStart < 12 ? dayStart : 0,
    );
  } on TypeError {
    throw const FormatException('Die Sicherungsdatei ist beschädigt.');
  }
}

/// Name der JSON-Datei innerhalb der ZIP-Sicherung.
const backupJsonName = 'innerweather-sicherung.json';

/// Sicherung als ZIP-Datei (ohne Passwort, lässt sich mit jedem Entpackprogramm öffnen).
Uint8List exportBackupZip(Backup b, {DateTime? now}) =>
    ZipEncoder().encodeBytes(Archive()..addFile(ArchiveFile.string(backupJsonName, exportBackup(b, now: now))));

/// ZIP-Dateien beginnen mit „PK“.
bool isZip(List<int> bytes) => bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

/// Liest eine ZIP-Sicherung. Fremde oder beschädigte Datei → [FormatException].
Backup parseBackupZip(List<int> bytes) {
  final List<int>? json;
  try {
    json = ZipDecoder().decodeBytes(bytes, verify: true).findFile(backupJsonName)?.readBytes();
  } catch (_) {
    throw const FormatException('Die Sicherungsdatei ist beschädigt.');
  }
  if (json == null) throw const FormatException('Keine Innerweather-Sicherung.');
  return parseBackup(utf8.decode(json));
}
