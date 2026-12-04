package de.innerweather.innerweather

import android.content.Intent
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Kanal für Systemfunktionen, die kein Flutter-Paket abdeckt (siehe lib/services/system_settings.dart)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "innerweather/system").setMethodCallHandler { call, result ->
            when (call.method) {
                // true = Android darf die App im Hintergrund einschränken (Erinnerungen können ausfallen)
                "isBatteryOptimized" -> {
                    val power = getSystemService(POWER_SERVICE) as PowerManager
                    result.success(!power.isIgnoringBatteryOptimizations(packageName))
                }
                // App-Infos öffnen; dort unter „Akku“ auf „Nicht eingeschränkt“ stellen
                "openAppSettings" -> {
                    startActivity(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
