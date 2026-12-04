import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../data/day_entry.dart';
import '../../data/summary.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../widgets/cards.dart';
import '../widgets/choices.dart';
import '../widgets/layout.dart';
import 'day_details_sheet.dart';
import 'overview_sheet.dart';

/// Monatskalender mit Farbe je Stimmung, Markierungen und Zugang zu Tagesblatt und Übersichten.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key, required this.state});

  final AppState state;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  int _offset = 0; // Monate vor/zurück
  bool _periodOnly = false;

  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month + _offset);
    final last = DateTime(first.year, first.month + 1, 0);
    final month = summarize(state.entries, first, last);
    final average = month.avgMood;
    final periodOnly = _periodOnly && state.showPeriod;
    final cycle = periodOnly ? cycleInfo(state.entries) : null;
    // Erwartete nächste Periode: ab dem geschätzten Beginn so viele Tage wie eine Periode im Schnitt dauert
    final expected = {
      if (cycle?.nextStart case final next?)
        for (var i = 0; i < cycle!.duration; i++) dateKey(DateTime(next.year, next.month, next.day + i)),
    };

    return PageList(children: [
      PageIntro(
        eyebrow: t('DEINE ÜBERSICHT'),
        title: t('Monatskalender'),
        intro: t(state.showPeriod
            ? 'Erkenne Zusammenhänge zwischen Stimmung, Periode und Symptomen.'
            : 'Erkenne Zusammenhänge zwischen Stimmung und Symptomen.'),
      ),
      if (state.showPeriod) ...[
        Choices(
          options: const ['Alles', 'Nur Periode'],
          isActive: (o) => (o == 'Nur Periode') == periodOnly,
          onTap: (o) => setState(() => _periodOnly = o == 'Nur Periode'),
        ),
        const SizedBox(height: 12),
      ],
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 19),
        decoration: cardDecoration,
        child: Column(children: [
          Row(children: [
            IconButton.outlined(
              tooltip: t('Vorheriger Monat'),
              onPressed: () => setState(() => _offset--),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child:
                  Text('${monthName(first.month)} ${first.year}', textAlign: TextAlign.center, style: cardTitleStyle),
            ),
            IconButton.outlined(
              tooltip: t('Nächster Monat'),
              onPressed: () => setState(() => _offset++),
              icon: const Icon(Icons.chevron_right),
            ),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            for (final d in weekdayShort)
              Expanded(
                child: Text(d,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF9AA39E), fontSize: 10, fontWeight: FontWeight.w600)),
              ),
          ]),
          const SizedBox(height: 7),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            childAspectRatio: 0.8, // höher, damit Zahl + Markierungen auch auf 320 px passen
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 1; i < first.weekday; i++) const SizedBox(),
              for (var d = 1; d <= last.day; d++)
                _DayCell(
                    state: state,
                    date: DateTime(first.year, first.month, d),
                    periodOnly: periodOnly,
                    expected: expected.contains(dateKey(DateTime(first.year, first.month, d)))),
            ],
          ),
          Container(
            margin: const EdgeInsets.only(top: 17),
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
            child: Wrap(spacing: 13, runSpacing: 9, children: [
              if (periodOnly)
                for (var p = 1; p <= 3; p++) _legend(ColorDot(periodShade(p)), periodLevels[p - 1]),
              if (periodOnly)
                _legend(const _ExpectedMark(), 'Erwartet')
              else ...[
                _legend(ColorDot(moodColors[2]), 'Gut'),
                _legend(ColorDot(moodColors[3]), 'Okay'),
                _legend(ColorDot(moodColors[5]), 'Schwer'),
                if (state.showPeriod) _legend(const Icon(Icons.water_drop, size: 11, color: periodRed), 'Periode'),
                if (state.showFaith) _legend(const Icon(Icons.auto_stories, size: 11, color: primary), 'Glaube'),
              ],
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      if (periodOnly) ...[
        Row(children: [
          _summaryTile(t('Ø Zyklus'), '${cycle?.avgLength ?? '–'}', t('Tage')),
          const SizedBox(width: 8),
          _summaryTile(t('Periodentage'), '${month.periodDays}', null),
        ]),
        const SizedBox(height: 10),
        Text(
          switch (cycle) {
            null => t('Trage deine Periode ein, dann wird hier dein Zyklus berechnet.'),
            (:final lastStart, nextStart: null, cycles: _, avgLength: _, duration: _) =>
              '${t('Letzter Beginn')}: ${formatShort(lastStart)}. '
                  '${t('Ab der zweiten eingetragenen Periode wird die Zykluslänge berechnet.')}',
            (:final lastStart, :final nextStart?, :final cycles, avgLength: _, duration: _) =>
              '${t('Letzter Beginn')}: ${formatShort(lastStart)}. '
                  '${t('Nächste Periode etwa am')} ${formatShort(nextStart)} '
                  '(${t('geschätzt aus')} ${cycles == 1 ? t('1 Zyklus') : '$cycles ${t('Zyklen')}'}).',
          },
          style: noteStyle,
        ),
      ] else
        Row(children: [
          _summaryTile(t('Ø Stimmung'), average == null ? '–' : formatDecimal(average), '/ 5'),
          if (state.showPeriod) ...[
            const SizedBox(width: 8),
            _summaryTile(t('Periodentage'), '${month.periodDays}', null),
          ],
        ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlineAction(
            icon: Icons.view_week_outlined,
            label: t('Wochenübersicht'),
            onPressed: () {
              final today = state.day;
              final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
              final sunday = DateTime(monday.year, monday.month, monday.day + 6);
              _openOverview(t('Wochenübersicht'), '${formatShort(monday)} – ${formatShort(sunday)}', monday, sunday);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlineAction(
            icon: Icons.calendar_month_outlined,
            label: t('Monatsübersicht'),
            onPressed: () =>
                _openOverview(t('Monatsübersicht'), '${monthName(first.month)} ${first.year}', first, last),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      Text(t('Mit jedem täglichen Eintrag wird dein Monatsbild aussagekräftiger.'),
          textAlign: TextAlign.center, style: noteStyle),
    ]);
  }

  void _openOverview(String title, String range, DateTime from, DateTime to) => showAppSheet(
        context,
        (_) => OverviewSheet(
          title: title,
          range: range,
          summary: summarize(state.entries, from, to),
          showPeriod: state.showPeriod,
          showFaith: state.showFaith,
        ),
      );

  Widget _legend(Widget mark, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        mark,
        const SizedBox(width: 4),
        Text(t(text), style: const TextStyle(color: Color(0xFF838E88), fontSize: 11)),
      ]);

  Widget _summaryTile(String label, String value, String? suffix) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E9E5)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Color(0xFF8D9792), fontSize: 11)),
            const SizedBox(height: 4),
            Text.rich(TextSpan(children: [
              TextSpan(
                  text: value,
                  style: const TextStyle(color: Color(0xFF385247), fontSize: 22, fontWeight: FontWeight.w700)),
              if (suffix != null)
                TextSpan(text: ' $suffix', style: const TextStyle(color: Color(0xFF919B96), fontSize: 11)),
            ])),
          ]),
        ),
      );
}

/// Ein Tag im Kalender; antippen öffnet das Tagesblatt.
class _DayCell extends StatelessWidget {
  const _DayCell({required this.state, required this.date, required this.periodOnly, required this.expected});

  final AppState state;
  final DateTime date;
  final bool periodOnly; // nur Periode zeigen (Farbe = Stärke), Stimmung und Glaube ausblenden
  final bool expected; // geschätzter Tag der nächsten Periode (nur bei [periodOnly])

  @override
  Widget build(BuildContext context) {
    final key = dateKey(date);
    final e = state.entries[key];
    final isToday = key == state.dayKey;
    final period = state.showPeriod && e != null && e.period > 0;
    final faith = !periodOnly && state.showFaith && e != null && e.hasFaith;
    final mood = !periodOnly && e != null && e.mood > 0;
    final label = [
      '${date.day}.',
      if (mood) '${t('Stimmung')} ${t(moodLabels[e.mood])}',
      if (period) '${t('Periode')} ${t('Stärke')} ${e.period}',
      if (faith) t('Glaube'),
      if (expected && !period) t('Periode erwartet'),
    ].join(', ');

    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('day-$key'),
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppSheet(
          context,
          (_) => DayDetailsSheet(date: date, entry: e, showPeriod: state.showPeriod, showFaith: state.showFaith),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 5, 3, 3),
          decoration: BoxDecoration(
            color: mood ? moodColors[e.mood] : (periodOnly && period ? periodShade(e.period) : surface),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: isToday ? primary : (expected && !period ? periodRed : const Color(0xFFEDF0ED)),
              width: isToday || (expected && !period) ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${date.day}',
                  style: TextStyle(
                      color: const Color(0xFF5E6C65),
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400)),
              // Markierungen schrumpfen auf schmalen Handys (Breite und Höhe) statt überzulaufen
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (period) ...[
                      const Icon(Icons.water_drop, size: 10, color: periodRed),
                      Text('${e.period}',
                          style: const TextStyle(color: periodRed, fontSize: 9, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 3),
                    ],
                    if (faith) ...[
                      const Icon(Icons.auto_stories, size: 10, color: primary),
                      const SizedBox(width: 3),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Legenden-Zeichen für erwartete Periodentage: roter Ring wie der Rahmen der Tage.
class _ExpectedMark extends StatelessWidget {
  const _ExpectedMark();

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: periodRed, width: 1.5)),
      );
}
