import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

/// Weiße Karte mit Titel, optionalem Hinweis rechts und optional aufklappbar.
class CheckinCard extends StatelessWidget {
  const CheckinCard({super.key, required this.title, this.hint, required this.children, this.expanded, this.onToggle});

  final String title;
  final String? hint;
  final List<Widget> children;

  /// null = immer offen; sonst aufklappbar über [onToggle].
  final bool? expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final open = expanded ?? true;
    final header = Row(children: [
      Expanded(child: Text(title, style: cardTitleStyle)),
      if (hint != null) ...[
        const SizedBox(width: 8),
        // Höchstbreite statt Flexible: bleibt rechts, lange Hinweise brechen um statt den Titel zu verdrängen
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Text(hint!, textAlign: TextAlign.right, style: hintStyle),
        ),
      ],
      if (expanded != null) ...[
        const SizedBox(width: 6),
        AnimatedRotation(
          turns: open ? 0.5 : 0,
          duration: const Duration(milliseconds: 150),
          child: const Icon(Icons.expand_more, color: faint),
        ),
      ],
    ]);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 19),
      decoration: cardDecoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (onToggle == null)
          header
        else
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(onTap: onToggle, borderRadius: BorderRadius.circular(8), child: header),
          ),
        if (open) ...[const SizedBox(height: 14), ...children],
      ]),
    );
  }
}

/// Folgefrage innerhalb einer Karte, durch eine Linie abgetrennt.
class SubQuestion extends StatelessWidget {
  const SubQuestion({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 17),
        padding: const EdgeInsets.only(top: 16),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: divider))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: labelStyle),
          const SizedBox(height: 10),
          ...children,
        ]),
      );
}

/// Überschrift für einen Bereich im Check-in (Körperlich / Seelisch).
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.icon, required this.title, this.tint = selectedGreen});

  final IconData icon;
  final String title;
  final Color tint; // pastelliges Abzeichen hinter dem Symbol

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 12),
        child: Semantics(
          header: true,
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: primary),
            ),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(color: primary, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

/// Beschriftete Angabe in Tagesblatt und Übersichten.
class DetailItem extends StatelessWidget {
  const DetailItem({super.key, required this.label, required this.child});

  /// Kurzform für reinen Text.
  DetailItem.text({super.key, required this.label, required String value}) : child = Text(value, style: valueStyle);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: labelStyle),
          const SizedBox(height: 3),
          child,
        ]),
      );
}

/// Farbiger Punkt (Stimmung, Legende).
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
