import 'package:material_ui/material_ui.dart';

import '../../data/categories.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../settings/settings_sheet.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

/// Bereich „Glaube“: Bibelstelle und geistliche Notizen des Tages, dazu die dauerhafte Gebetsliste.
class FaithPage extends StatelessWidget {
  const FaithPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final e = state.entry;
    final prayers = state.prayers;
    return PageList(children: [
      PageIntro(
        eyebrow: formatDay(state.day).toUpperCase(),
        title: t('Geistliches Leben'),
        intro: t('Halte fest, was Gott dir heute sagt und wofür du betest.'),
        action: SettingsButton(state: state),
      ),
      CheckinCard(title: t('Bibelstelle des Tages'), children: [
        NoteField(
          value: e.bibleVerse,
          hint: t('z. B. Psalm 23,1'),
          maxLines: 4,
          onChanged: (v) => state.edit(() => e.bibleVerse = v),
        ),
      ]),
      for (final c in faithCategories)
        CheckinCard(title: t(c.title), children: [
          NoteField(
            value: e.faithNotes[c.key] ?? '',
            hint: t(c.hint),
            minLines: c.key == 'godAtWork' || c.key == 'important' ? 2 : 4, // Reflexion und Gebet sind meist länger
            maxLines: 12,
            onChanged: (v) => state.edit(() => v.trim().isEmpty ? e.faithNotes.remove(c.key) : e.faithNotes[c.key] = v),
          ),
        ]),
      CheckinCard(
        title: t('Gebetsanliegen'),
        hint: prayers.isEmpty ? null : '${prayers.length}',
        children: [
          Text(t('Bleiben jeden Tag stehen, bis du sie rausnimmst.'), style: noteStyle),
          const SizedBox(height: 10),
          AddField(hint: t('Anliegen hinzufügen'), onAdd: (v) => state.changePrayers(() => prayers.add(v))),
          for (final (i, prayer) in prayers.indexed)
            RemovableRow(
              text: prayer,
              leading: const Icon(Icons.favorite_border, size: 16, color: faint),
              removeTooltip: '${t('Rausnehmen')}: $prayer',
              onRemove: () => state.changePrayers(() => prayers.removeAt(i)),
            ),
        ],
      ),
      const SaveNote(),
    ]);
  }
}
