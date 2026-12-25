package app.keyboardthemes

import android.content.Intent
import android.provider.Settings.ACTION_INPUT_METHOD_SETTINGS
import android.provider.Settings.Secure
import android.view.inputmethod.InputMethodManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.keyboardthemes/platform")
            .setMethodCallHandler { call, result ->
                val manager = getSystemService(InputMethodManager::class.java)
                when (call.method) {
                    "sharedDirectory" -> result.success(filesDir.absolutePath)
                    "status" -> {
                        val current = Secure.getString(contentResolver, Secure.DEFAULT_INPUT_METHOD) ?: ""
                        result.success(
                            mapOf(
                                "enabled" to manager.enabledInputMethodList.any { it.packageName == packageName },
                                "selected" to current.startsWith("$packageName/"),
                            ),
                        )
                    }
                    "openSettings" -> {
                        startActivity(Intent(ACTION_INPUT_METHOD_SETTINGS))
                        result.success(null)
                    }
                    "showPicker" -> {
                        manager.showInputMethodPicker()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
