import 'dart:io';

import 'package:flutter/services.dart';

/// Systemfunktionen über den eigenen Kanal (Android: MainActivity.kt, iOS: AppDelegate.swift).
class SystemSettings {
  static const _channel = MethodChannel('innerweather/system');

  /// Android: Darf das System die App im Hintergrund einschränken? Dann können Erinnerungen ausfallen.
  static Future<bool> isBatteryOptimized() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isBatteryOptimized') ?? false;
    } on Exception {
      return false;
    }
  }

  /// Android: App-Infos öffnen (dort Akku auf „Nicht eingeschränkt“ stellen).
  static Future<void> openAppSettings() => _channel.invokeMethod('openAppSettings');

  /// iOS: Datei oder Ordner vom iCloud-/iTunes-Backup ausnehmen (Android regelt das über das Manifest).
  static Future<void> excludeFromBackup(String path) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod('excludeFromBackup', path);
    } on Exception {
      // Ohne Ausnahme läuft die App weiter; die Daten landen dann im iCloud-Backup
    }
  }
}
