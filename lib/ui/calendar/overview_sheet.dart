import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../data/summary.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../widgets/cards.dart';
import '../widgets/layout.dart';

/// Wochen- oder Monatsübersicht: fasst die Antworten des Zeitraums zusammen.
class OverviewSheet extends StatelessWidget {
  const OverviewSheet({
    super.key,
    required this.title,
    required this.range,
    required this.summary,
    required this.showPeriod,
    required this.showFaith,
  });

  final String title, range;
  final Summary summary;
  final bool showPeriod, showFaith;

  @override
  Widget build(BuildContext context) => SheetBody(
        title: title,
        subtitle: range,
        children: summary.days == 0
            ? [Text(t('Für diesen Zeitraum gibt es noch keine Einträge.'), style: introStyle)]
            : _items(),
      );

  List<Widget> _items() {
    final s = summary;
    final mood = s.avgMood;
    DetailItem text(String label, String value) => DetailItem.text(label: t(label), value: value);

    return [
      text('Eingetragene Tage', '${s.days} ${t('von')} ${s.totalDays}'),
      if (mood != null)
        DetailItem(
          label: t('Stimmung'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ø ${formatDecimal(mood)} / 5', style: valueStyle),
            const SizedBox(height: 6),
            Wrap(spacing: 12, runSpacing: 6, children: [
              for (final MapEntry(key: m, value: n)
                  in s.moodCounts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
                Row(mainAxisSize: MainAxisSize.min, children: [
                  ColorDot(moodColors[m], size: 12),
                  const SizedBox(width: 5),
                  Text('${t(moodLabels[m])} $n×', style: const TextStyle(color: ink, fontSize: 13)),
                ]),
            ]),
          ]),
        ),
      if (s.sleep.isNotEmpty)
        text(
            'Schlaf',
            [
              for (final x in sleepOptions)
                if (s.sleep[x] != null) '${t(x)} ${s.sleep[x]}×'
            ].join(' · ')),
      if (s.topFeelings.isNotEmpty)
        text('Häufigste Gefühle', s.topFeelings.map((f) => '${f.key} (${f.value})').join(', ')),
      for (final c in symptomCategories)
        if (s.symptomDays(c.key) > 0)
          text(
              c.label,
              [
                '${dayCount(s.symptomDays(c.key))} · ${t('meist')} ${t(s.commonTime(c.key)!).toLowerCase()}',
                if (s.triggers(c.key).isNotEmpty) '${t('Auslöser')}: ${s.triggers(c.key).join('; ')}',
              ].join('\n')),
      if (s.meals > 0)
        text('Gegessen',
            '${s.meals} ${t(s.meals == 1 ? 'Mahlzeit' : 'Mahlzeiten')} · ${s.mealsFull} ${t('davon satt')}'),
      if (showPeriod && s.periodDays > 0)
        text(
            'Periode',
            '${dayCount(s.periodDays)} · Ø ${t('Stärke')} ${formatDecimal(s.avgPeriod!)} · '
                '${dayCount(s.periodSymptomDays)} ${t('mit Beschwerden')}'),
      if (s.gratitude.isNotEmpty) text('Dafür war ich dankbar', s.gratitude.map((g) => '• $g').join('\n')),
      if (showFaith && s.faithDays > 0)
        text(
            'Glaube',
            [
              '${dayCount(s.faithDays)} ${t('mit Einträgen')}',
              if (s.bibleVerses.isNotEmpty) '${t('Bibelstellen')}: ${s.bibleVerses.join('; ')}',
            ].join('\n')),
    ];
  }
}
