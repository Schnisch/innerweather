import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../theme.dart';

/// Antippbare Kachel; grün oder (für die Periode) rötlich.
class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.active,
    required this.onTap,
    required this.child,
    this.height = 44,
    this.rose = false,
  });

  final bool active;
  final VoidCallback onTap;
  final Widget child;
  final double height;
  final bool rose;

  @override
  Widget build(BuildContext context) {
    final fg = rose
        ? (active ? const Color(0xFFA25454) : const Color(0xFF8E7C79))
        : (active ? const Color(0xFF315B49) : const Color(0xFF7A8781));
    final bg = rose ? (active ? const Color(0xFFF8E9E6) : const Color(0xFFFCFBFA)) : (active ? selectedGreen : surface);
    final border = rose
        ? (active ? const Color(0xFFBF7773) : const Color(0xFFE8E5E4))
        : (active ? const Color(0xFF648573) : const Color(0xFFE2E7E3));
    final radius = BorderRadius.circular(rose ? 12 : 11);
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: border, width: active ? 2 : 1)),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: fg),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: fg, fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.w400),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gleich breite Kacheln nebeneinander; Einzel- oder Mehrfachauswahl ergibt sich aus [isActive]/[onTap].
/// Die Optionen sind deutsche Texte und werden bei der Anzeige übersetzt.
class Choices extends StatelessWidget {
  const Choices({
    super.key,
    required this.options,
    required this.isActive,
    required this.onTap,
    this.maxWidth = double.infinity,
  });

  final List<String> options;
  final bool Function(String) isActive;
  final void Function(String) onTap;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Row(children: [
            for (final (i, o) in options.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: Tile(active: isActive(o), onTap: () => onTap(o), child: Text(t(o)))),
            ],
          ]),
        ),
      );
}

/// Große Kacheln mit Symbol (Profil, Glaube an/aus).
class BigChoice extends StatelessWidget {
  const BigChoice({super.key, required this.options, required this.current, required this.onSelect, this.height = 160});

  /// (Wert, deutsche Beschriftung, Symbol)
  final List<(String, String, IconData)> options;
  final String? current;
  final void Function(String value) onSelect;
  final double height;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final (i, (value, label, icon)) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: Tile(
              active: current == value,
              height: height,
              onTap: () => onSelect(value),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 56, color: primary),
                const SizedBox(height: 12),
                Text(t(label), style: const TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ],
      ]);
}

const genderOptions = [('frau', 'Frau', Icons.female), ('mann', 'Mann', Icons.male)];
const spiritualOptions = [('ja', 'Ja, gerne', Icons.auto_stories_outlined), ('nein', 'Nein, danke', Icons.close)];

/// Umrandeter Knopf mit Symbol (Übersichten, Sicherung).
class OutlineAction extends StatelessWidget {
  const OutlineAction({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          backgroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      );
}
