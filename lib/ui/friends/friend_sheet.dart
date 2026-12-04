import 'package:material_ui/material_ui.dart';

import '../../data/friend.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../pickers.dart';
import '../widgets/choices.dart';
import '../widgets/inputs.dart';
import '../widgets/layout.dart';

/// Öffnet das Blatt zum Anlegen ([friend] = null) oder Bearbeiten.
Future<void> showFriendSheet(BuildContext context, AppState state, Friend? friend) =>
    showAppSheet(context, (_) => FriendSheet(state: state, friend: friend));

class FriendSheet extends StatefulWidget {
  const FriendSheet({super.key, required this.state, required this.friend});

  final AppState state;
  final Friend? friend;

  @override
  State<FriendSheet> createState() => _FriendSheetState();
}

class _FriendSheetState extends State<FriendSheet> {
  // Entwurf: Änderungen werden erst mit „Speichern“ übernommen
  late final Friend _draft = widget.friend?.copy() ?? Friend.create();

  bool get _isNew => widget.friend == null;

  void _save() {
    _draft.name = _draft.name.trim();
    widget.state.saveFriend(_draft);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Freund löschen?')),
        content: Text('${_draft.name} ${t('wird aus deinem Freundesbuch entfernt.')}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t('Abbrechen'))),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: FilledButton.styleFrom(backgroundColor: periodRed),
            child: Text(t('Löschen')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    widget.state.deleteFriend(widget.friend!);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SheetBody(
        title: t(_isNew ? 'Freund hinzufügen' : 'Freund bearbeiten'),
        children: [
          _label('Name'),
          NoteField(
            value: _draft.name,
            hint: t('Name'),
            maxLines: 1,
            onChanged: (v) => setState(() => _draft.name = v),
          ),
          _label('Wie oft möchtest du Zeit miteinander verbringen?'),
          Choices(
            options: frequencies,
            isActive: (o) => _draft.frequency == o,
            onTap: (o) => setState(() => _draft.frequency = o),
          ),
          _label('Letztes Treffen'),
          _DateField(
            value: _draft.lastMet,
            onPick: () async {
              final picked = await pickDate(context, _draft.lastMet);
              if (picked != null) setState(() => _draft.lastMet = picked);
            },
            onClear: () => setState(() => _draft.lastMet = null),
            extra: TextButton(
              onPressed: () => setState(() => _draft.lastMet = DateTime.now()),
              style: TextButton.styleFrom(foregroundColor: primary),
              child: Text(t('Heute')),
            ),
          ),
          _label('Geburtstag'),
          _DateField(
            value: _draft.birthday,
            onPick: () async {
              final picked = await pickDate(context, _draft.birthday ?? DateTime(1995));
              if (picked != null) setState(() => _draft.birthday = picked);
            },
            onClear: () => setState(() => _draft.birthday = null),
          ),
          _label('Vorlieben'),
          NoteField(
            value: _draft.likes,
            hint: t('z. B. Lieblingsessen, Hobbys, Geschenkideen …'),
            minLines: 2,
            maxLines: 6,
            onChanged: (v) => _draft.likes = v,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _draft.name.trim().isEmpty ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(t('Speichern')),
          ),
          if (!_isNew)
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(t('Löschen')),
                style: TextButton.styleFrom(foregroundColor: periodRed),
              ),
            ),
        ],
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(t(text), style: labelStyle),
      );
}

/// Datum anzeigen und per Tipp ändern, mit ✕ zum Leeren.
class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onPick, required this.onClear, this.extra});

  final DateTime? value;
  final VoidCallback onPick, onClear;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: Tile(
            active: value != null,
            onTap: onPick,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.event, size: 18),
              const SizedBox(width: 8),
              Text(value == null ? t('Nicht eingetragen') : formatDate(value!)),
            ]),
          ),
        ),
        if (extra != null) extra!,
        if (value != null)
          IconButton(
            tooltip: t('Entfernen'),
            onPressed: onClear,
            icon: const Icon(Icons.close, size: 18, color: faint),
          ),
      ]);
}
