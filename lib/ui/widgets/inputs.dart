import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../theme.dart';

/// Textfeld für Notizen. Übernimmt neue Werte von außen (z. B. Tageswechsel, Wiederherstellen),
/// ohne beim eigenen Tippen dazwischenzufunken.
class NoteField extends StatefulWidget {
  const NoteField({
    super.key,
    required this.value,
    required this.hint,
    required this.onChanged,
    this.minLines = 1,
    this.maxLines = 3,
  });

  final String value;
  final String hint;
  final ValueChanged<String> onChanged;
  final int minLines, maxLines;

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> {
  late final _ctrl = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(NoteField old) {
    super.didUpdateWidget(old);
    // Nur bei echter Änderung von außen ersetzen (Leerzeichen am Ende nicht als Änderung werten)
    if (widget.value.trim() != _ctrl.text.trim()) _ctrl.text = widget.value;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _ctrl,
        onChanged: widget.onChanged,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        textCapitalization: TextCapitalization.sentences,
        style: inputStyle,
        decoration: inputDecoration(widget.hint),
      );
}

/// Textfeld mit Plus-Knopf; meldet den getrimmten, nicht leeren Text und leert sich.
class AddField extends StatefulWidget {
  const AddField({super.key, required this.hint, required this.onAdd});

  final String hint;
  final ValueChanged<String> onAdd;

  @override
  State<AddField> createState() => _AddFieldState();
}

class _AddFieldState extends State<AddField> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _add() {
    final value = _ctrl.text.trim();
    _ctrl.clear();
    if (value.isNotEmpty) widget.onAdd(value);
  }

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            // onEditingComplete statt onSubmitted: Tastatur bleibt offen für den nächsten Eintrag
            onEditingComplete: _add,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            style: inputStyle,
            decoration: inputDecoration(widget.hint),
          ),
        ),
        const SizedBox(width: 7),
        IconButton.filled(
          tooltip: widget.hint,
          onPressed: _add,
          icon: const Icon(Icons.add),
          style: IconButton.styleFrom(
            backgroundColor: primary,
            minimumSize: const Size(46, 46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
        ),
      ]);
}

/// Tags mit ✕ zum Entfernen.
class TagChips extends StatelessWidget {
  const TagChips({super.key, required this.tags, required this.onRemove});

  final List<String> tags;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) => tags.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final tag in tags)
              InputChip(
                label: Text(tag),
                labelStyle: const TextStyle(color: Color(0xFF567063), fontSize: 12),
                backgroundColor: const Color(0xFFEDF2ED),
                side: BorderSide.none,
                shape: const StadiumBorder(),
                deleteButtonTooltipMessage: '${t('Entfernen')}: $tag',
                onDeleted: () => onRemove(tag),
              ),
          ]),
        );
}

/// Listenzeile mit Text und ✕ (Mahlzeiten, Gebetsanliegen).
class RemovableRow extends StatelessWidget {
  const RemovableRow({
    super.key,
    required this.text,
    required this.removeTooltip,
    required this.onRemove,
    this.leading,
    this.trailing,
  });

  final String text;
  final String removeTooltip;
  final VoidCallback onRemove;
  final Widget? leading, trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(child: Text(text, style: const TextStyle(color: ink, fontSize: 14))),
          if (trailing != null) trailing!,
          IconButton(
              tooltip: removeTooltip, onPressed: onRemove, icon: const Icon(Icons.close, size: 18, color: faint)),
        ]),
      );
}
