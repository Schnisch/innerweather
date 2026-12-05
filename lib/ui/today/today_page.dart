import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../data/day_entry.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../backup_actions.dart';
import '../settings/settings_sheet.dart';
import '../widgets/cards.dart';
import '../widgets/choices.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

/// Tages-Check-in: Stimmung, Körperlich, Seelisch.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final e = state.entry;
    return PageList(children: [
      PageIntro(
        eyebrow: formatDay(state.day).toUpperCase(),
        title: t('Wie geht es dir heute?'),
        intro: t(''),
        action: SettingsButton(state: state),
      ),
      if (state.backupDue(DateTime.now())) _BackupReminderCard(state: state),
      _MoodCard(state: state),
      SectionHeader(icon: Icons.accessibility_new, title: t('Körperlich'), tint: peachSoft),
      if (state.showPeriod) _PeriodCard(state: state),
      CheckinCard(title: t('Wie habe ich geschlafen?'), children: [
        Choices(options: sleepOptions, isActive: (o) => e.sleep == o, onTap: (o) => state.edit(() => e.sleep = o)),
      ]),
      _MealsCard(state: state),
      SectionHeader(icon: Icons.psychology_outlined, title: t('Seelisch'), tint: lavenderSoft),
      CheckinCard(title: t('Welche Gefühle hatte ich heute?'), children: [
        AddField(
          hint: t('Gefühl hinzufügen'),
          onAdd: (v) => e.feelings.contains(v) ? null : state.edit(() => e.feelings.add(v)),
        ),
        TagChips(tags: e.feelings, onRemove: (tag) => state.edit(() => e.feelings.remove(tag))),
      ]),
      for (final c in symptomCategories) _SymptomCard(state: state, key: ValueKey(c.key), category: c),
      CheckinCard(title: t('Dafür bin ich heute dankbar:'), children: [
        NoteField(
          value: e.gratitude,
          hint: t('Schreib etwas auf …'),
          minLines: 3,
          maxLines: 6,
          onChanged: (v) => state.edit(() => e.gratitude = v),
        ),
      ]),
      const SaveNote(),
    ]);
  }
}

/// Hinweis, eine Sicherung zu speichern (alle 30 Tage, sobald es etwas zu verlieren gibt).
class _BackupReminderCard extends StatelessWidget {
  const _BackupReminderCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final last = state.lastBackup;
    return CheckinCard(
      title: t('Zeit für eine Sicherung'),
      children: [
        Text(
          last == null
              ? t('Du hast noch keine Sicherung. Ohne Sicherung sind deine Einträge bei Verlust oder Wechsel des Handys weg.')
              : '${t('Deine letzte Sicherung ist vom')} ${formatDate(last)}.',
          style: introStyle,
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => exportBackupFile(context, state),
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: Text(t('Jetzt sichern')),
              style: FilledButton.styleFrom(backgroundColor: primary),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: state.snoozeBackupReminder, child: Text(t('Später'))),
        ]),
      ],
    );
  }
}

class _MoodCard extends StatelessWidget {
  const _MoodCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final mood = state.entry.mood;
    return CheckinCard(
      title: t('Wie geht es mir heute?'),
      hint: mood > 0 ? t(moodLabels[mood]) : '1–5',
      children: [
        LayoutBuilder(builder: (context, box) {
          // 5 Kreise inkl. Vergrößerung bei Auswahl (1,08) und kleinen Lücken
          final size = ((box.maxWidth - 16) / 5 / 1.08).clamp(32.0, 50.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (var s = 1; s <= 5; s++) _moodDot(s, size, selected: mood == s)],
          );
        }),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(t('Sehr gut'), style: hintStyle),
          Text(t('Schlecht'), style: hintStyle),
        ]),
      ],
    );
  }

  Widget _moodDot(int s, double size, {required bool selected}) => Semantics(
        button: true,
        selected: selected,
        label: '$s – ${t(moodLabels[s])}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => state.edit(() => state.entry.mood = s),
          child: AnimatedScale(
            scale: selected ? 1.08 : 1,
            duration: const Duration(milliseconds: 150),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: moodColors[s],
                shape: BoxShape.circle,
                border: Border.all(color: selected ? primary : Colors.transparent, width: 2),
                boxShadow:
                    selected ? const [BoxShadow(color: Color(0x294A7364), blurRadius: 10, offset: Offset(0, 3))] : null,
              ),
              child: Text('$s', style: const TextStyle(color: Color(0xFF52615A), fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      );
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final e = state.entry;
    return CheckinCard(
      title: t('Periode'),
      hint: e.period > 0 ? '${t('Stärke')} ${e.period}' : t('Keine Auswahl = Nein'),
      children: [
        Row(children: [
          for (var level = 1; level <= 3; level++) ...[
            if (level > 1) const SizedBox(width: 8),
            Expanded(
              child: Tile(
                rose: true,
                height: 66,
                active: e.period == level,
                onTap: () => state.edit(() {
                  e.period = e.period == level ? 0 : level;
                  if (e.period == 0) e.periodSymptoms = '';
                }),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.filled(level, const Icon(Icons.water_drop, size: 16))),
                  const SizedBox(height: 6),
                  Text(t(periodLevels[level - 1])),
                ]),
              ),
            ),
          ],
        ]),
        if (e.period > 0)
          SubQuestion(title: t('Konkrete Beschwerden?'), children: [
            Choices(
              options: yesNoOptions,
              maxWidth: 220,
              isActive: (o) => e.periodSymptoms == o,
              onTap: (o) => state.edit(() => e.periodSymptoms = o),
            ),
            // Text bleibt erhalten, wenn man auf „Nein“ wechselt (wird nur ausgeblendet)
            if (e.periodSymptoms == 'Ja') ...[
              const SizedBox(height: 10),
              NoteField(
                value: e.periodNotes,
                hint: t('Welche Beschwerden?'),
                onChanged: (v) => state.edit(() => e.periodNotes = v),
              ),
            ],
          ]),
      ],
    );
  }
}

/// Mahlzeiten: zugeklappt, bis man sie öffnet.
class _MealsCard extends StatefulWidget {
  const _MealsCard({required this.state});

  final AppState state;

  @override
  State<_MealsCard> createState() => _MealsCardState();
}

class _MealsCardState extends State<_MealsCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final meals = state.entry.meals;
    return CheckinCard(
      title: t('Was habe ich gegessen?'),
      hint: meals.isEmpty ? null : '${meals.length}',
      expanded: _open,
      onToggle: () => setState(() => _open = !_open),
      children: [
        AddField(hint: t('Mahlzeit hinzufügen'), onAdd: (v) => state.edit(() => meals.add(Meal(v)))),
        for (final (i, meal) in meals.indexed)
          RemovableRow(
            text: meal.name,
            removeTooltip: '${t('Entfernen')}: ${meal.name}',
            onRemove: () => state.edit(() => meals.removeAt(i)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(t('Satt?'), style: hintStyle),
              const SizedBox(width: 6),
              SizedBox(
                width: 120,
                child: Choices(
                  options: yesNoOptions,
                  isActive: (o) => meal.full == o,
                  onTap: (o) => state.edit(() => meal.full = meal.full == o ? '' : o),
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

/// Belastung mit Tageszeiten; die Frage nach dem Auslöser erscheint erst, wenn eine Tageszeit gewählt ist.
/// Abwählen blendet sie nur aus, der Text bleibt erhalten.
class _SymptomCard extends StatelessWidget {
  const _SymptomCard({super.key, required this.state, required this.category});

  final AppState state;
  final ({String key, String title, String label, String? hint}) category;

  @override
  Widget build(BuildContext context) {
    final e = state.entry;
    final picked = e.timesFor(category.key);
    return CheckinCard(
      title: t(category.title),
      hint: category.hint == null ? null : t(category.hint!),
      children: [
        Choices(
          options: times,
          isActive: picked.contains,
          onTap: (time) => state.edit(() => picked.remove(time) ? null : picked.add(time)),
        ),
        if (picked.isNotEmpty)
          SubQuestion(title: t('Gab es einen Auslöser?'), children: [
            NoteField(
              value: e.triggerNotes[category.key] ?? '',
              hint: t('Was hat es ausgelöst?'),
              onChanged: (v) => state.edit(
                  () => v.trim().isEmpty ? e.triggerNotes.remove(category.key) : e.triggerNotes[category.key] = v),
            ),
          ]),
      ],
    );
  }
}
