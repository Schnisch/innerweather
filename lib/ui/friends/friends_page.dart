import 'package:material_ui/material_ui.dart';

import '../../data/friend.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../settings/settings_sheet.dart';
import '../widgets/layout.dart';
import 'friend_sheet.dart';

/// Freundesbuch: wer dran ist, ein Treffen zu bekommen, steht oben und ist markiert.
class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final friends = sortFriends(state.friends, today);
    return PageList(children: [
      PageIntro(
        eyebrow: formatDay(state.day).toUpperCase(),
        title: t('Vertraute'),
        intro: t('Damit du niemanden aus den Augen verlierst.'),
        action: SettingsButton(state: state),
      ),
      FilledButton.icon(
        onPressed: () => showFriendSheet(context, state, null),
        icon: const Icon(Icons.person_add_alt),
        label: Text(t('Freund hinzufügen')),
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 16),
      if (friends.isEmpty)
        Text(t('Noch keine Freunde eingetragen.'), textAlign: TextAlign.center, style: introStyle)
      else ...[
        for (final f in friends) _FriendCard(state: state, friend: f, today: today),
        const SizedBox(height: 4),
        Text(t('Oft: alle 3 Wochen · Gelegentlich: alle 8 Wochen · Selten: alle 12 Wochen'),
            textAlign: TextAlign.center, style: noteStyle),
      ],
    ]);
  }
}

class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.state, required this.friend, required this.today});

  final AppState state;
  final Friend friend;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final f = friend;
    final days = f.daysSinceMet(today);
    final due = f.isDue(today);
    final lastMet = days == null ? t('Noch kein Treffen eingetragen') : '${t('Letztes Treffen')}: ${daysAgo(days)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: cardDecoration.copyWith(
        border: Border.all(color: due ? dueColor : line, width: due ? 2 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => showFriendSheet(context, state, f),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 10, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(f.name, style: cardTitleStyle)),
                _Chip(t(f.frequency)),
                const SizedBox(width: 7),
              ]),
              const SizedBox(height: 8),
              _line(Icons.schedule, lastMet, color: due ? dueColor : null),
              if (due) _line(Icons.notifications_active_outlined, t('Treffen fällig'), color: dueColor, bold: true),
              if (f.birthday != null) _line(Icons.cake_outlined, formatDate(f.birthday!)),
              if (f.likes.trim().isNotEmpty) _line(Icons.favorite_border, f.likes.trim()),
              if (days != 0)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => state.metToday(f),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(t('Heute getroffen')),
                    style: TextButton.styleFrom(foregroundColor: primary),
                  ),
                )
              else
                const SizedBox(height: 8),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text, {Color? color, bool bold = false}) => Padding(
        padding: const EdgeInsets.only(top: 4, right: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 16, color: color ?? faint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: color ?? const Color(0xFF59675F),
                    fontSize: 13,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
          ),
        ]),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: selectedGreen, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: const TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}
