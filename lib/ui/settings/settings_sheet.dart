import 'package:material_ui/material_ui.dart';

import '../../l10n/privacy.dart';
import '../../l10n/strings.dart';
import '../../services/system_settings.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../backup_actions.dart';
import '../pickers.dart';
import '../widgets/cards.dart';
import '../widgets/choices.dart';
import '../widgets/layout.dart';

/// Zahnrad oben rechts auf „Heute“ und „Glaube“.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: t('Einstellungen'),
        onPressed: () => showAppSheet(context, (_) => SettingsSheet(state: state)),
        icon: const Icon(Icons.settings_outlined, color: primary),
      );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state, // Änderungen hier betreffen die ganze App und das Blatt
        builder: (context, _) {
          final reminder = state.reminder;
          return SheetBody(title: t('Einstellungen'), children: [
            _Section(
              title: t('Profil'),
              note: t('Ausgeblendete Angaben bleiben gespeichert.'),
              content: BigChoice(options: genderOptions, current: state.gender, height: 110, onSelect: state.setGender),
            ),
            _Section(
              title: t('Geistliches Leben'),
              note: t('Bibelstellen und Gebetsanliegen im Bereich „Glaube“.'),
              trailing: Switch(value: state.showFaith, activeTrackColor: primary, onChanged: state.setSpiritual),
            ),
            _Section(
              title: t('Sprache'),
              content: Choices(
                options: const ['Deutsch', 'English'],
                maxWidth: 280,
                isActive: (o) => o == (lang == 'en' ? 'English' : 'Deutsch'),
                onTap: (o) => state.setLang(o == 'English' ? 'en' : 'de'),
              ),
            ),
            _Section(
              title: t('Tägliche Erinnerung'),
              trailing: Switch(
                value: reminder != null,
                activeTrackColor: primary,
                onChanged: (on) => state.setReminder(on ? 20 * 60 : null),
              ),
              content: reminder == null
                  ? null
                  : Choices(
                      options: [formatTime(context, reminder)],
                      maxWidth: 140,
                      isActive: (_) => true,
                      onTap: (_) async {
                        final picked = await pickTime(context, reminder);
                        if (picked != null) await state.setReminder(picked);
                      },
                    ),
              error: state.reminderError,
            ),
            _Section(
              title: t('Geburtstags-Erinnerung'),
              note: t('Am Geburtstag um 9:00 Uhr eine Benachrichtigung für jeden Freund mit eingetragenem Geburtstag.'),
              trailing: Switch(
                value: state.birthdayReminder,
                activeTrackColor: primary,
                onChanged: state.setBirthdayReminder,
              ),
              error: state.birthdayError,
            ),
            if (state.batteryOptimized && (state.reminder != null || state.birthdayReminder))
              _Section(
                title: t('Erinnerungen kommen nicht an?'),
                note: t('Manche Handys beenden Apps im Hintergrund, um Akku zu sparen. Öffne die App-Infos, tippe '
                    'auf „Akku“ und wähle „Nicht eingeschränkt“.'),
                content: OutlineAction(
                  icon: Icons.battery_alert_outlined,
                  label: t('Akku-Einstellungen öffnen'),
                  onPressed: SystemSettings.openAppSettings,
                ),
              ),
            _Section(
              title: t('Tag beginnt um'),
              note: t('Einträge vor dieser Uhrzeit zählen zum Vortag.'),
              trailing: DropdownButton<int>(
                value: state.dayStart,
                underline: const SizedBox.shrink(),
                items: [
                  for (var h = 0; h < 12; h++) DropdownMenuItem(value: h, child: Text(formatTime(context, h * 60))),
                ],
                onChanged: (h) => h == null ? null : state.setDayStart(h),
              ),
            ),
            _Section(
              title: t('Datensicherung'),
              note: [
                t('Deine Daten liegen nur auf diesem Handy und werden beim Deinstallieren gelöscht. '
                    'Speichere ab und zu eine Sicherung, z. B. in „Downloads“. Sie ist nicht verschlüsselt – bewahre sie sicher auf.'),
                if (state.lastBackup case final last?) '${t('Letzte Sicherung')}: ${formatDate(last)}',
              ].join('\n'),
              content: Row(children: [
                Expanded(
                  child: OutlineAction(
                    icon: Icons.upload_file_outlined,
                    label: t('Exportieren'),
                    onPressed: () => exportBackupFile(context, state),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlineAction(
                    icon: Icons.restore,
                    label: t('Wiederherstellen'),
                    onPressed: () => restoreBackupFile(context, state),
                  ),
                ),
              ]),
              message: state.backupMessage,
            ),
            _Section(
              title: t('Datenschutz'),
              note: t('Alles bleibt auf deinem Gerät. Die App hat keinen Internetzugriff.'),
              content: OutlineAction(
                icon: Icons.privacy_tip_outlined,
                label: t('Datenschutzerklärung'),
                onPressed: () => showAppSheet(context, (_) => const PrivacySheet()),
              ),
            ),
          ]);
        },
      );
}

/// Abschnitt im Einstellungs-Blatt: Überschrift (+ Schalter rechts), Erklärung, Inhalt, Meldung.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.note, this.trailing, this.content, this.message, this.error});

  final String title;
  final String? note, message, error;
  final Widget? trailing, content;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(title, style: labelStyle)), if (trailing != null) trailing!]),
          if (note != null) ...[const SizedBox(height: 4), Text(note!, style: noteStyle)],
          if (content != null) ...[const SizedBox(height: 10), content!],
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(message!, style: const TextStyle(color: primary, fontSize: 12)),
          ],
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error!, style: const TextStyle(color: periodRed, fontSize: 12)),
          ],
        ]),
      );
}

/// Datenschutzerklärung in der App (ohne Internet, daher als Text eingebaut).
class PrivacySheet extends StatelessWidget {
  const PrivacySheet({super.key});

  @override
  Widget build(BuildContext context) => SheetBody(
        title: t('Datenschutzerklärung'),
        children: [for (final (title, text) in privacySections()) DetailItem.text(label: title, value: text)],
      );
}
