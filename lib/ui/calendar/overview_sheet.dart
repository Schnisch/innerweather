import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../data/summary.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../widgets/cards.dart';
import '../widgets/layout.dart';

/// Wochen- oder Monatsübersicht: oben die Kernzahlen, darunter Bereiche mit Kurzfassung, die man aufklappen kann.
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
    final symptoms = [
      for (final c in symptomCategories)
        if (s.symptomDays(c.key) > 0) c
    ];
    Widget text(String value) => Text(value, style: valueStyle);

    final sections = [
      if (mood != null)
        _Section(
          title: t('Stimmung'),
          summary: '${t('meist')} ${t(moodLabels[_top(s.moodCounts)])}',
          children: [
            Wrap(spacing: 12, runSpacing: 6, children: [
              for (final MapEntry(key: m, value: n)
                  in s.moodCounts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
                Row(mainAxisSize: MainAxisSize.min, children: [
                  ColorDot(moodColors[m], size: 12),
                  const SizedBox(width: 5),
                  Text('${t(moodLabels[m])} $n×', style: const TextStyle(color: ink, fontSize: 13)),
                ]),
            ]),
          ],
        ),
      if (s.sleep.isNotEmpty)
        _Section(
          title: t('Schlaf'),
          summary: '${t('meist')} ${t(_top(s.sleep))}',
          children: [
            text([
              for (final x in sleepOptions)
                if (s.sleep[x] != null) '${t(x)} ${s.sleep[x]}×'
            ].join(' · ')),
          ],
        ),
      if (s.topFeelings.isNotEmpty)
        _Section(
          title: t('Häufigste Gefühle'),
          summary: s.topFeelings.take(2).map((f) => f.key).join(', '),
          children: [text(s.topFeelings.map((f) => '${f.key} (${f.value})').join(', '))],
        ),
      if (symptoms.isNotEmpty)
        _Section(
          title: t('Beschwerden'),
          summary: symptoms.map((c) => t(c.label)).join(', '),
          children: [
            for (final c in symptoms)
              DetailItem.text(
                label: t(c.label),
                value: [
                  '${dayCount(s.symptomDays(c.key))} · ${t('meist')} ${t(s.commonTime(c.key)!).toLowerCase()}',
                  if (s.triggers(c.key).isNotEmpty) '${t('Auslöser')}: ${s.triggers(c.key).join('; ')}',
                ].join('\n'),
              ),
          ],
        ),
      if (s.meals > 0)
        _Section(
          title: t('Gegessen'),
          summary: '${s.meals} ${t(s.meals == 1 ? 'Mahlzeit' : 'Mahlzeiten')} · ${s.mealsFull} ${t('davon satt')}',
        ),
      if (showPeriod && s.periodDays > 0)
        _Section(
          title: t('Periode'),
          summary: dayCount(s.periodDays),
          children: [
            text('Ø ${t('Stärke')} ${formatDecimal(s.avgPeriod!)} · '
                '${dayCount(s.periodSymptomDays)} ${t('mit Beschwerden')}'),
          ],
        ),
      if (s.gratitude.isNotEmpty)
        _Section(
          title: t('Dafür war ich dankbar'),
          summary: s.gratitude.first,
          children: [text(s.gratitude.map((g) => '• $g').join('\n'))],
        ),
      if (showFaith && s.faithDays > 0)
        _Section(
          title: t('Glaube'),
          summary: '${dayCount(s.faithDays)} ${t('mit Einträgen')}',
          children: [
            if (s.bibleVerses.isNotEmpty) text('${t('Bibelstellen')}: ${s.bibleVerses.join('; ')}'),
          ],
        ),
    ];

    return [
      Row(children: [
        _stat(t('Eingetragene Tage'), '${s.days}', '${t('von')} ${s.totalDays}'),
        if (mood != null) ...[
          const SizedBox(width: 8),
          _stat(t('Ø Stimmung'), formatDecimal(mood), '/ 5'),
        ],
      ]),
      const SizedBox(height: 12),
      for (final (i, section) in sections.indexed) ...[
        if (i > 0) const Divider(height: 1, color: divider),
        section,
      ],
    ];
  }

  /// Häufigster Wert einer Zählung.
  static T _top<T>(Map<T, int> counts) => counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;

  Widget _stat(String label, String value, String suffix) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 4),
            Text.rich(TextSpan(children: [
              TextSpan(text: value, style: const TextStyle(color: primary, fontSize: 22, fontWeight: FontWeight.w700)),
              TextSpan(text: ' $suffix', style: const TextStyle(color: faint, fontSize: 11)),
            ])),
          ]),
        ),
      );
}

/// Bereich mit Titel und Kurzfassung; Einzelheiten erst nach dem Aufklappen.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.summary, this.children = const []});

  final String title, summary;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final subtitle = Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: hintStyle);
    if (children.isEmpty) {
      return ListTile(contentPadding: EdgeInsets.zero, title: Text(title, style: cardTitleStyle), subtitle: subtitle);
    }
    return ExpansionTile(
      title: Text(title, style: cardTitleStyle),
      subtitle: subtitle,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 14),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.centerLeft,
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: primary,
      collapsedIconColor: faint,
      children: children,
    );
  }
}
