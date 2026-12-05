import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/day_entry.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Speichert alle Daten als ZIP-Datei an einem Ort, den man im System-Dialog wählt.
Future<void> exportBackupFile(BuildContext context, AppState state) async {
  try {
    final uri = await FilePicker.saveFile(
      fileName: 'innerweather-sicherung-${dateKey(DateTime.now())}.zip',
      bytes: exportBackupZip(state.toBackup()),
      mimeType: 'application/zip',
      dialogTitle: t('Sicherung exportieren'),
    );
    if (uri != null) await state.markBackupExported();
  } catch (_) {
    state.showBackupMessage(t('Die Sicherung konnte nicht gespeichert werden.'));
  }
}

/// Liest eine Sicherungsdatei (ZIP oder ältere JSON-Datei) ein
/// und ersetzt nach Rückfrage alle Daten auf dem Handy.
Future<void> restoreBackupFile(BuildContext context, AppState state) async {
  final Backup backup;
  try {
    final files = await FilePicker.pickFiles(dialogTitle: t('Sicherung wiederherstellen'));
    if (files.isEmpty) return; // abgebrochen
    final bytes = await files.first.readAsBytes();
    // ältere Versionen speicherten reines JSON
    backup = isZip(bytes) ? parseBackupZip(bytes) : parseBackup(utf8.decode(bytes));
  } on FormatException catch (e) {
    state.showBackupMessage(t(e.message));
    return;
  } catch (_) {
    state.showBackupMessage(t('Die Datei konnte nicht geöffnet werden.'));
    return;
  }
  if (!context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(t('Sicherung wiederherstellen?')),
      content: Text('${dayCount(backup.entries.length)}, ${backup.prayers.length} ${t('Gebetsanliegen')}, '
          '${backup.friends.length} ${t('Vertraute')}.\n\n'
          '${t('Alle Einträge auf diesem Handy werden durch die Sicherung ersetzt.')}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t('Abbrechen'))),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          style: FilledButton.styleFrom(backgroundColor: primary),
          child: Text(t('Wiederherstellen')),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await state.restore(backup);
  } catch (_) {
    state.showBackupMessage(t('Wiederherstellen fehlgeschlagen. Deine bisherigen Daten sind unverändert.'));
  }
}
