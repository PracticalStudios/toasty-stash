package toasty.stash

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import android.view.Display
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Hosts the Flutter app and the `toasty.stash/photo_picker` channel
 * (entity images, D15): `pickImage` opens the system photo picker
 * (`MediaStore.ACTION_PICK_IMAGES` from Android 13, the document picker
 * before), so no storage permission is needed. The picked image is decoded
 * at most `maxDimension` pixels on its longest side and compressed until it
 * is at most `maxBytes` (PNG when it has transparency and fits, else JPEG
 * from quality 90 down to 45), off the main thread. Answers
 * `{bytes, mimeType}`, null when the user cancelled, or an error
 * `too_large` / `unreadable` / `unavailable` / `busy`.
 *
 * Also asks for the display's highest refresh rate at the current
 * resolution (D36.7) when it starts, and again on `requestHighRefreshRate`
 * of the `toasty.stash/display` channel, which answers
 * `{modeId, refreshRate}` (null when the display offers one mode only).
 *
 * `cost` on the `toasty.stash/network` channel answers
 * `{metered, dataSaver}` for the active network (D44: the video start
 * cache pre-fetches only when allowed).
 * `transport` answers wifi / ethernet / cellular / other / none, and
 * `wifiSettings` opens the system Wi-Fi settings (D51.1 connect screen).
 * `openUrl` {url} opens an http/https address with the user's browser and
 * answers false when the scheme is not allowed or nothing can handle it.
 *
 * `becomingNoisy` is sent on the `toasty.stash/audio` channel when
 * audio is about to come out of the speaker because headphones were
 * unplugged or a Bluetooth headset disconnected
 * (`AudioManager.ACTION_AUDIO_BECOMING_NOISY`, R22 E7): the app pauses
 * audible playback. video_player's ExoPlayer already handles audio focus
 * (`handleAudioFocus` is on unless mixWithOthers) but not this broadcast.
 * `otherAudioActive` on the same channel answers true while another app
 * plays or a call is on (asked on return, before a video goes on aloud).
 *
 * `setSecure` {secure} on the `toasty.stash/window` channel turns
 * `FLAG_SECURE` on or off (Settings > Privacy & security > Block
 * screenshots, D50.6): screenshots, screen recording and the app-switcher
 * snapshot show nothing of the app.
 *
 * `setRecentsScreenshot` {hide} on the same channel hides or shows the
 * app-switcher snapshot for "Hide in app switcher" through
 * `Activity.setRecentsScreenshotEnabled` (Android 13+, API 33). It answers
 * true when the platform applied it and false on older versions (where the
 * Dart-side shield draws its own cover instead).
 *
 * `toasty.stash/levels` (D67, the full-screen player's swipes):
 * `brightness` answers this window's brightness 0..1 (the system value
 * while the window has no override of its own); `setBrightness` {value}
 * overrides it for this window only, and a null or negative value gives
 * the screen back to the system setting. `volume` answers the media
 * (music) stream's level 0..1; `setVolume` {value} sets it without the
 * system volume panel and answers the level it landed on.
 *
 * `toasty.stash/files` (C13, R24): `saveAs` {path, name, mimeType}
 * opens the system "save to" picker (`ACTION_CREATE_DOCUMENT`, no storage
 * permission) and copies the app's file there off the main thread.
 * Answers the saved document's URI, null when the user cancelled, or an
 * error `busy` / `unavailable` / `write_failed`.
 *
 * `toasty.stash/updates` (D103, the in-app updater): see [AppUpdater].
 */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var maxDimension = DEFAULT_MAX_DIMENSION
    private var maxBytes = DEFAULT_MAX_BYTES
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var audioChannel: MethodChannel? = null
    private var savePending: MethodChannel.Result? = null
    private var saveSource: String? = null
    private var noisyRegistered = false
    private var updater: AppUpdater? = null
    private var networkCallback: ConnectivityManager.NetworkCallback? = null
    private val noisyReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY) {
                audioChannel?.invokeMethod("becomingNoisy", null)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestHighestRefreshRate()
        // D91.1: rotation is Android's full-app turn, no crossfade, as in
        // the YouTube app (replaces the D71.5 crossfade). The turn's speed
        // belongs to the system, not the app.
        window.attributes = window.attributes.apply {
            rotationAnimation = WindowManager.LayoutParams.ROTATION_ANIMATION_ROTATE
        }
        val filter = IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY)
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                // A protected system broadcast; no other app can send it.
                registerReceiver(noisyReceiver, filter, Context.RECEIVER_EXPORTED)
            } else {
                registerReceiver(noisyReceiver, filter)
            }
            noisyRegistered = true
        } catch (e: Exception) {
            noisyRegistered = false
        }
    }

    /** This window's brightness 0..1, else the system setting's. */
    private fun windowBrightness(): Double {
        val own = window.attributes.screenBrightness
        if (own >= 0f) return own.toDouble()
        val system = Settings.System.getInt(
            contentResolver,
            Settings.System.SCREEN_BRIGHTNESS,
            SYSTEM_BRIGHTNESS_MAX / 2,
        )
        return (system.toDouble() / SYSTEM_BRIGHTNESS_MAX).coerceIn(0.0, 1.0)
    }

    /** The media (music) stream's level 0..1. */
    private fun musicVolume(): Double {
        val am = getSystemService(AudioManager::class.java)
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        if (max <= 0) return 0.0
        return am.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / max
    }

    /**
     * Prefers the display mode with the highest refresh rate at the current
     * resolution (120 Hz panels otherwise often stay at 60 Hz for apps).
     * Returns the chosen mode, or null when there is no choice.
     */
    private fun requestHighestRefreshRate(): Map<String, Any>? {
        val display: Display = (if (Build.VERSION.SDK_INT >= 30) display else null)
            ?: @Suppress("DEPRECATION") windowManager.defaultDisplay
            ?: return null
        val current = display.mode
        val best = display.supportedModes
            .filter {
                it.physicalWidth == current.physicalWidth &&
                    it.physicalHeight == current.physicalHeight
            }
            .maxByOrNull { it.refreshRate } ?: return null
        val attrs = window.attributes
        if (attrs.preferredDisplayModeId != best.modeId) {
            attrs.preferredDisplayModeId = best.modeId
            window.attributes = attrs
        }
        return mapOf("modeId" to best.modeId, "refreshRate" to best.refreshRate.toDouble())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audioChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_CHANNEL)
        audioChannel?.setMethodCallHandler { call, result ->
            if (call.method != "otherAudioActive") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val am = getSystemService(AudioManager::class.java)
            result.success(am.isMusicActive || am.mode != AudioManager.MODE_NORMAL)
        }
        val updatesChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATES_CHANNEL)
        updater = AppUpdater(this, updatesChannel, worker, main).also {
            updatesChannel.setMethodCallHandler(it::handle)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FILES_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "saveAs") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (savePending != null) {
                    result.error("busy", "A save is already open", null)
                    return@setMethodCallHandler
                }
                val path = call.argument<String>("path")
                if (path == null || !File(path).isFile) {
                    result.error("unavailable", "No file to save", null)
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(call.argument<String>("mimeType") ?: "application/zip")
                    .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name") ?: File(path).name)
                try {
                    savePending = result
                    saveSource = path
                    startActivityForResult(intent, REQUEST_SAVE)
                } catch (e: Exception) {
                    savePending = null
                    saveSource = null
                    result.error("unavailable", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DISPLAY_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "requestHighRefreshRate") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    result.success(requestHighestRefreshRate())
                } catch (e: Exception) {
                    result.error("unavailable", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WINDOW_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        if (call.argument<Boolean>("secure") == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    // "Hide in app switcher" (Android 13+): the platform
                    // hides the snapshot itself, so the app need not cover
                    // itself (which blanked it behind system popups).
                    "setRecentsScreenshot" -> {
                        if (Build.VERSION.SDK_INT >= 33) {
                            setRecentsScreenshotEnabled(call.argument<Boolean>("hide") != true)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LEVELS_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "brightness" -> result.success(windowBrightness())
                        "setBrightness" -> {
                            val v = call.argument<Double>("value")
                            val attrs = window.attributes
                            attrs.screenBrightness = if (v == null || v < 0) {
                                WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                            } else {
                                v.toFloat().coerceIn(MIN_WINDOW_BRIGHTNESS, 1f)
                            }
                            window.attributes = attrs
                            result.success(null)
                        }
                        "volume" -> result.success(musicVolume())
                        "setVolume" -> {
                            val am = getSystemService(AudioManager::class.java)
                            val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                            val v = (call.argument<Double>("value") ?: 0.0).coerceIn(0.0, 1.0)
                            // Flags 0: no system volume panel over the video.
                            am.setStreamVolume(AudioManager.STREAM_MUSIC, Math.round(v * max).toInt(), 0)
                            result.success(musicVolume())
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("unavailable", e.message, null)
                }
            }
        // Push events: the default network changed (available, lost or its
        // capabilities changed). The Dart side listens only while the app
        // is in the foreground; cancelling unregisters the callback.
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, NETWORK_EVENTS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    startNetworkEvents(events)
                }

                override fun onCancel(arguments: Any?) {
                    stopNetworkEvents()
                }
            })
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NETWORK_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "cost" -> try {
                        val cm = getSystemService(ConnectivityManager::class.java)
                        val dataSaver = cm.restrictBackgroundStatus ==
                            ConnectivityManager.RESTRICT_BACKGROUND_STATUS_ENABLED
                        result.success(
                            mapOf("metered" to cm.isActiveNetworkMetered, "dataSaver" to dataSaver),
                        )
                    } catch (e: Exception) {
                        result.error("unavailable", e.message, null)
                    }
                    // D51.1 connect screen: how the phone is connected
                    // (mobile-data warning) and the Wi-Fi settings fix.
                    "transport" -> try {
                        val cm = getSystemService(ConnectivityManager::class.java)
                        val caps = cm.getNetworkCapabilities(cm.activeNetwork)
                        val kind = when {
                            caps == null -> "none"
                            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
                            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
                            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
                            else -> "other"
                        }
                        result.success(kind)
                    } catch (e: Exception) {
                        result.error("unavailable", e.message, null)
                    }
                    "wifiSettings" -> try {
                        startActivity(
                            Intent(Settings.ACTION_WIFI_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                    // Opens an http/https link in the user's browser (the
                    // app never fetches it itself). Answers false when no
                    // activity can handle it or the scheme is not allowed.
                    "openUrl" -> {
                        val uri = call.argument<String>("url")?.let { Uri.parse(it) }
                        val scheme = uri?.scheme?.lowercase()
                        if (uri == null || (scheme != "http" && scheme != "https")) {
                            result.success(false)
                        } else {
                            try {
                                startActivity(
                                    Intent(Intent.ACTION_VIEW, uri)
                                        .addCategory(Intent.CATEGORY_BROWSABLE)
                                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                                )
                                result.success(true)
                            } catch (e: Exception) {
                                result.success(false)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "pickImage") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("busy", "A photo pick is already open", null)
                    return@setMethodCallHandler
                }
                maxDimension = call.argument<Int>("maxDimension") ?: DEFAULT_MAX_DIMENSION
                maxBytes = call.argument<Int>("maxBytes") ?: DEFAULT_MAX_BYTES
                val intent = if (Build.VERSION.SDK_INT >= 33) {
                    Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
                } else {
                    Intent(Intent.ACTION_GET_CONTENT)
                        .setType("image/*")
                        .addCategory(Intent.CATEGORY_OPENABLE)
                }
                try {
                    pending = result
                    startActivityForResult(intent, REQUEST_PICK)
                } catch (e: Exception) {
                    pending = null
                    result.error("unavailable", e.message, null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_SAVE) {
            onSaveResult(resultCode, data)
            return
        }
        if (requestCode != REQUEST_PICK) return
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        val maxDim = maxDimension
        val limit = maxBytes
        worker.execute {
            try {
                val out = encode(uri, maxDim, limit)
                main.post {
                    if (out == null) {
                        result.error("too_large", null, null)
                    } else {
                        result.success(mapOf("bytes" to out.first, "mimeType" to out.second))
                    }
                }
            } catch (e: Throwable) {
                main.post { result.error("unreadable", e.message, null) }
            }
        }
    }

    /** Copies the pending save's file to the document the user chose. */
    private fun onSaveResult(resultCode: Int, data: Intent?) {
        val result = savePending ?: return
        val source = saveSource
        savePending = null
        saveSource = null
        val target = data?.data
        if (resultCode != Activity.RESULT_OK || target == null || source == null) {
            result.success(null)
            return
        }
        worker.execute {
            try {
                val out = contentResolver.openOutputStream(target)
                    ?: throw IllegalStateException("No output stream for the document")
                out.use { o -> File(source).inputStream().use { it.copyTo(o) } }
                main.post { result.success(target.toString()) }
            } catch (e: Throwable) {
                main.post { result.error("write_failed", e.message, null) }
            }
        }
    }

    /** Sends "changed" to [events] whenever the default network changes. */
    private fun startNetworkEvents(events: EventChannel.EventSink) {
        stopNetworkEvents()
        try {
            val cm = getSystemService(ConnectivityManager::class.java)
            val callback = object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) = ping()
                override fun onLost(network: Network) = ping()
                override fun onCapabilitiesChanged(
                    network: Network,
                    caps: NetworkCapabilities,
                ) = ping()

                private fun ping() {
                    main.post {
                        // Ignore a callback that arrives after unregistering.
                        if (networkCallback === this) events.success("changed")
                    }
                }
            }
            networkCallback = callback
            cm.registerDefaultNetworkCallback(callback)
        } catch (e: Exception) {
            networkCallback = null
            events.error("unavailable", e.message, null)
        }
    }

    private fun stopNetworkEvents() {
        val callback = networkCallback ?: return
        networkCallback = null
        try {
            getSystemService(ConnectivityManager::class.java)
                .unregisterNetworkCallback(callback)
        } catch (e: Exception) {
            // Already unregistered.
        }
    }

    override fun onDestroy() {
        stopNetworkEvents()
        if (noisyRegistered) {
            try {
                unregisterReceiver(noisyReceiver)
            } catch (e: Exception) {
                // Already gone.
            }
            noisyRegistered = false
        }
        audioChannel = null
        updater?.dispose()
        updater = null
        worker.shutdown()
        super.onDestroy()
    }

    /** Decodes [uri] with its longest side at most [maxDim] pixels. */
    private fun decode(uri: Uri, maxDim: Int): Bitmap {
        if (Build.VERSION.SDK_INT >= 28) {
            val source = ImageDecoder.createSource(contentResolver, uri)
            return ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                val w = info.size.width
                val h = info.size.height
                val longest = maxOf(w, h)
                if (longest > maxDim) {
                    val s = maxDim.toDouble() / longest
                    decoder.setTargetSize(maxOf(1, (w * s).toInt()), maxOf(1, (h * s).toInt()))
                }
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri).use { BitmapFactory.decodeStream(it, null, bounds) }
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxDim) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val raw = contentResolver.openInputStream(uri).use {
            BitmapFactory.decodeStream(it, null, options)
        } ?: throw IllegalArgumentException("Not an image")
        val longest = maxOf(raw.width, raw.height)
        if (longest <= maxDim) return raw
        val s = maxDim.toDouble() / longest
        val scaled = Bitmap.createScaledBitmap(
            raw,
            maxOf(1, (raw.width * s).toInt()),
            maxOf(1, (raw.height * s).toInt()),
            true,
        )
        if (scaled !== raw) raw.recycle()
        return scaled
    }

    /** The image as PNG or JPEG bytes of at most [limit]; null when too large. */
    private fun encode(uri: Uri, maxDim: Int, limit: Int): Pair<ByteArray, String>? {
        val bitmap = decode(uri, maxDim)
        try {
            if (bitmap.hasAlpha()) {
                val png = compress(bitmap, Bitmap.CompressFormat.PNG, 100)
                if (png.size <= limit) return Pair(png, "image/png")
            }
            var quality = 90
            while (quality >= 45) {
                val jpeg = compress(bitmap, Bitmap.CompressFormat.JPEG, quality)
                if (jpeg.size <= limit) return Pair(jpeg, "image/jpeg")
                quality -= 15
            }
            return null
        } finally {
            bitmap.recycle()
        }
    }

    private fun compress(bitmap: Bitmap, format: Bitmap.CompressFormat, quality: Int): ByteArray {
        val out = ByteArrayOutputStream()
        bitmap.compress(format, quality, out)
        return out.toByteArray()
    }

    companion object {
        private const val CHANNEL = "toasty.stash/photo_picker"
        private const val DISPLAY_CHANNEL = "toasty.stash/display"
        private const val NETWORK_CHANNEL = "toasty.stash/network"
        private const val NETWORK_EVENTS_CHANNEL = "toasty.stash/network/events"
        private const val AUDIO_CHANNEL = "toasty.stash/audio"
        private const val FILES_CHANNEL = "toasty.stash/files"
        private const val WINDOW_CHANNEL = "toasty.stash/window"
        private const val LEVELS_CHANNEL = "toasty.stash/levels"
        private const val UPDATES_CHANNEL = "toasty.stash/updates"
        private const val SYSTEM_BRIGHTNESS_MAX = 255
        private const val MIN_WINDOW_BRIGHTNESS = 0.01f
        private const val REQUEST_PICK = 7301
        private const val REQUEST_SAVE = 7302
        private const val DEFAULT_MAX_DIMENSION = 2048
        private const val DEFAULT_MAX_BYTES = 4 * 1024 * 1024
    }
}
