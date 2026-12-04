import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../data/day_entry.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../widgets/cards.dart';
import '../widgets/layout.dart';

/// Alle Einträge eines Tages zum Nachlesen (aus dem Kalender).
class DayDetailsSheet extends StatelessWidget {
  const DayDetailsSheet({
    super.key,
    required this.date,
    required this.entry,
    required this.showPeriod,
    required this.showFaith,
  });

  final DateTime date;
  final DayEntry? entry;
  final bool showPeriod, showFaith;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final items = e == null ? const <Widget>[] : _details(e);
    return SheetBody(
      title: formatDay(date),
      children: items.isEmpty ? [Text(t('Kein Eintrag an diesem Tag.'), style: introStyle)] : items,
    );
  }

  List<Widget> _details(DayEntry e) {
    // Tageszeiten in fester Reihenfolge und übersetzt
    String when(List<String> picked) => [
          for (final x in times)
            if (picked.contains(x)) t(x)
        ].join(', ');
    String full(String v) => switch (v) { 'Ja' => ' · ${t('satt')}', 'Nein' => ' · ${t('nicht satt')}', _ => '' };
    DetailItem text(String label, String value) => DetailItem.text(label: t(label), value: value);

    return [
      if (e.mood > 0)
        DetailItem(
          label: t('Stimmung'),
          child: Row(children: [
            ColorDot(moodColors[e.mood], size: 14),
            const SizedBox(width: 8),
            Text('${t(moodLabels[e.mood])} (${e.mood}/5)', style: valueStyle),
          ]),
        ),
      if (showPeriod && e.period > 0)
        text(
            'Periode',
            [
              [
                '${t('Stärke')} ${e.period}',
                if (e.periodSymptoms.isNotEmpty) '${t('Beschwerden')}: ${t(e.periodSymptoms)}',
              ].join(' · '),
              if (e.periodSymptoms == 'Ja' && e.periodNotes.trim().isNotEmpty) e.periodNotes.trim(),
            ].join('\n')),
      if (e.sleep.isNotEmpty) text('Schlaf', t(e.sleep)),
      if (e.meals.isNotEmpty) text('Gegessen', [for (final m in e.meals) '${m.name}${full(m.full)}'].join('\n')),
      if (e.feelings.isNotEmpty) text('Gefühle', e.feelings.join(', ')),
      for (final c in symptomCategories)
        if (e.timesFor(c.key).isNotEmpty)
          text(
              c.label,
              [
                when(e.timesFor(c.key)),
                if (e.triggerNotes[c.key] != null) '${t('Auslöser')}: ${e.triggerNotes[c.key]}',
              ].join('\n')),
      if (e.gratitude.trim().isNotEmpty) text('Dafür bin ich heute dankbar', e.gratitude.trim()),
      if (showFaith && e.bibleVerse.trim().isNotEmpty) text('Bibelstelle', e.bibleVerse.trim()),
      if (showFaith)
        for (final c in faithCategories)
          if ((e.faithNotes[c.key] ?? '').trim().isNotEmpty) text(c.title, e.faithNotes[c.key]!.trim()),
    ];
  }
}
