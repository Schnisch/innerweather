import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../backup_actions.dart';
import '../pickers.dart';
import '../widgets/choices.dart';
import '../widgets/layout.dart';

/// Gerüst der Fragen beim ersten Öffnen.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.eyebrow, required this.title, required this.intro, required this.children});

  final String eyebrow, title, intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: PageList(children: [
            PageIntro(eyebrow: eyebrow, title: title, intro: intro),
            ...children,
            const SizedBox(height: 16),
            Text(t('Du kannst das jederzeit in den Einstellungen ändern.'),
                textAlign: TextAlign.center, style: noteStyle),
          ]),
        ),
      );
}

/// Schritt 1: Profil; nach einer Neuinstallation alternativ direkt aus einer Sicherung starten.
class GenderScreen extends StatelessWidget {
  const GenderScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => _OnboardingPage(
        eyebrow: t('WILLKOMMEN'),
        title: t('Wer bist du?'),
        intro: t('Damit zeigen wir dir nur die Fragen, die zu dir passen.'),
        children: [
          BigChoice(
            options: genderOptions,
            current: null,
            onSelect: (g) => state.setGender(g, firstStart: true),
          ),
          const SizedBox(height: 28),
          Text(t('Du hattest Innerweather schon einmal?'), textAlign: TextAlign.center, style: noteStyle),
          TextButton.icon(
            onPressed: () => restoreBackupFile(context, state),
            icon: const Icon(Icons.restore, size: 18),
            label: Text(t('Sicherung wiederherstellen')),
            style: TextButton.styleFrom(foregroundColor: primary),
          ),
          if (state.backupMessage != null)
            Text(state.backupMessage!,
                textAlign: TextAlign.center, style: const TextStyle(color: periodRed, fontSize: 12)),
        ],
      );
}

/// Schritt 2: Bereich „Glaube“ an oder aus.
class SpiritualScreen extends StatelessWidget {
  const SpiritualScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => _OnboardingPage(
        eyebrow: t('GEISTLICHES LEBEN'),
        title: t('Möchtest du auch deinen Glauben festhalten?'),
        intro: t('Dann bekommst du einen eigenen Bereich für Bibelstellen und Gebetsanliegen.'),
        children: [
          BigChoice(options: spiritualOptions, current: null, onSelect: (v) => state.setSpiritual(v == 'ja')),
        ],
      );
}

/// Schritt 3: Uhrzeit der täglichen Erinnerung.
class ReminderSetupScreen extends StatefulWidget {
  const ReminderSetupScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ReminderSetupScreen> createState() => _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends State<ReminderSetupScreen> {
  int _minutes = 20 * 60;
  bool _busy = false; // verhindert Doppeltipps während der Berechtigungs-Abfrage

  Future<void> _finish(int? minutes) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final state = widget.state;
    if (minutes != null) await state.setReminder(minutes);
    state.finishReminderSetup();
    final error = state.reminderError;
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) => _OnboardingPage(
        eyebrow: t('TÄGLICHE ERINNERUNG'),
        title: t('Wann möchtest du erinnert werden?'),
        intro: t('Einmal am Tag erinnern wir dich an deinen Check-in.'),
        children: [
          Tile(
            active: true,
            height: 120,
            onTap: () async {
              final picked = await pickTime(context, _minutes);
              if (picked != null && mounted) setState(() => _minutes = picked);
            },
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.notifications_outlined, size: 28),
              const SizedBox(height: 6),
              Text(formatTime(context, _minutes), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 8),
          Text(t('Tippe auf die Uhrzeit, um sie zu ändern.'), textAlign: TextAlign.center, style: noteStyle),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : () => _finish(_minutes),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: Text(t('Erinnerung aktivieren')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy ? null : () => _finish(null),
            style: TextButton.styleFrom(foregroundColor: muted, minimumSize: const Size.fromHeight(48)),
            child: Text(t('Überspringen')),
          ),
        ],
      );
}
