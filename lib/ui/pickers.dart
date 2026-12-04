import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// Öffnet die Uhrzeit-Auswahl; Ergebnis in Minuten nach Mitternacht oder null bei Abbruch.
Future<int?> pickTime(BuildContext context, int minutes) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    helpText: t('Uhrzeit wählen'),
    cancelText: t('Abbrechen'),
    confirmText: 'OK',
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: lang == 'de'),
      child: child!,
    ),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}

/// „20:00“ bzw. „8:00 PM“.
String formatTime(BuildContext context, int minutes) {
  final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  return lang == 'en' ? time.format(context) : '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
}

/// Öffnet die Datumsauswahl (bis heute); null bei Abbruch.
Future<DateTime?> pickDate(BuildContext context, DateTime? initial, {DateTime? firstDate}) {
  final today = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? today,
    firstDate: firstDate ?? DateTime(1900),
    lastDate: today,
    helpText: t('Datum wählen'),
    cancelText: t('Abbrechen'),
    confirmText: 'OK',
  );
}
