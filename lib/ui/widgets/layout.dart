import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../theme.dart';
import 'logo.dart';

/// Scrollbare Seite mit maximaler Breite (Handy und Tablet).
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(padding: const EdgeInsets.fromLTRB(18, 20, 18, 32), children: children),
        ),
      );
}

/// Seitenkopf: Logo (optional mit Knopf rechts), Eyebrow, Titel, Einleitung.
class PageIntro extends StatelessWidget {
  const PageIntro({super.key, required this.eyebrow, required this.title, required this.intro, this.action});

  final String eyebrow, title, intro;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Logo()), if (action != null) action!]),
          const SizedBox(height: 34),
          Text(eyebrow, style: eyebrowStyle),
          const SizedBox(height: 8),
          Text(title, style: h1Style),
          const SizedBox(height: 8),
          Text(intro, style: introStyle),
        ]),
      );
}

/// Hinweis unten auf den Eingabeseiten.
class SaveNote extends StatelessWidget {
  const SaveNote({super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.cloud_done_outlined, size: 14, color: faint),
          const SizedBox(width: 6),
          Text(t('Wird automatisch gespeichert.'), style: noteStyle),
        ]),
        const SizedBox(height: 4),
        Text(t('Deine Daten bleiben auf diesem Gerät.'), textAlign: TextAlign.center, style: noteStyle),
      ]);
}

/// Öffnet ein Blatt von unten im Stil der App.
Future<void> showAppSheet(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: background,
      builder: builder,
    );

/// Inhalt eines Blatts: Titel, optionaler Untertitel, scrollbarer Inhalt.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: SingleChildScrollView(
            // unten Platz für die Tastatur, damit Eingabefelder sichtbar bleiben
            padding: EdgeInsets.fromLTRB(18, 24, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: sheetTitleStyle),
              if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: introStyle)],
              const SizedBox(height: 16),
              ...children,
            ]),
          ),
        ),
      );
}
