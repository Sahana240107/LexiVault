package com.lexivault.app.lexivault

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.speech.RecognizerIntent
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/** Pronunciation, voice capture and shared text, using Android itself. */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var shared: String? = null
    private var listening: MethodChannel.Result? = null
    private var saving: MethodChannel.Result? = null
    private var backup = ""
    private var tts: TextToSpeech? = null
    private var ttsReady = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) readShared(intent)
        tts = TextToSpeech(this) { status ->
            ttsReady = status == TextToSpeech.SUCCESS
            if (ttsReady) tts?.language = Locale.US
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lexivault/device")
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeShared" -> {
                    result.success(shared)
                    shared = null
                }
                "speak" -> {
                    if (ttsReady) {
                        tts?.speak(call.arguments as String, TextToSpeech.QUEUE_FLUSH, null, "word")
                    }
                    result.success(ttsReady)
                }
                "listen" -> listen(result)
                "reminder" -> {
                    val time = call.arguments as String?
                    if (time != null) askToNotify()
                    Reminders.setDaily(this, time)
                    result.success(null)
                }
                "recap" -> {
                    val on = Reminders.toggleRecap(this)
                    if (on) askToNotify()
                    result.success(on)
                }
                "save" -> {
                    saving?.success(false)
                    saving = result
                    backup = call.argument<String>("text") ?: ""
                    val create = Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE)
                        .setType("application/json")
                        .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                    startActivityForResult(create, SAVE)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun askToNotify() {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf("android.permission.POST_NOTIFICATIONS"), 4103)
        }
    }

    private fun listen(result: MethodChannel.Result) {
        if (listening != null) {
            result.success(null)
            return
        }
        val request = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
            .putExtra(RecognizerIntent.EXTRA_PROMPT, "Say a word or phrase")
        try {
            listening = result
            startActivityForResult(request, SPEECH)
        } catch (e: ActivityNotFoundException) {
            listening = null
            result.error("unavailable", "Voice input is not available on this device", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == SAVE) {
            val uri = data?.data
            if (resultCode != Activity.RESULT_OK || uri == null) {
                saving?.success(false)
            } else {
                try {
                    contentResolver.openOutputStream(uri)!!.use { it.write(backup.toByteArray()) }
                    saving?.success(true)
                } catch (e: Exception) {
                    saving?.error("save", e.message, null)
                }
            }
            saving = null
            return
        }
        if (requestCode != SPEECH) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val heard = if (resultCode == Activity.RESULT_OK) {
            data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
        } else null
        listening?.success(heard)
        listening = null
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        readShared(intent)
        if (shared != null) channel?.invokeMethod("shared", null)
    }

    private fun readShared(intent: Intent) {
        if (intent.action == Intent.ACTION_SEND && intent.type == "text/plain") {
            shared = intent.getStringExtra(Intent.EXTRA_TEXT)
        }
    }

    override fun onDestroy() {
        tts?.shutdown()
        super.onDestroy()
    }

    private companion object {
        const val SPEECH = 4101
        const val SAVE = 4102
    }
}
