package toasty.stash

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.UUID
import java.util.concurrent.ExecutorService

/**
 * The in-app updater's Android side (D103), channel `toasty.stash/updates`.
 *
 * - `abis` answers `Build.SUPPORTED_ABIS` (most preferred first) so Dart can
 *   pick the matching release APK.
 * - `canInstall` answers `PackageManager.canRequestPackageInstalls()`;
 *   `openInstallSettings` opens `ACTION_MANAGE_UNKNOWN_APP_SOURCES` for this
 *   app (the "Install unknown apps" switch).
 * - `install` {path}: BEFORE anything is committed, checks that the APK is
 *   this app (same package name), is newer (version code), and is signed by
 *   the same certificate as the installed app (or a later key in the APK's
 *   own rotation lineage that includes ours). Then it streams the file into
 *   a PackageInstaller session and commits it. Errors: `not_permitted`,
 *   `signature_mismatch`, `not_newer`, `unreadable`, `failed`.
 *   Progress arrives as `installStatus` {status: pending_user_action |
 *   success | aborted | failure, message} calls to Dart.
 *
 * No FileProvider or storage permission: the APK sits in the app's private
 * cache and is read directly.
 *
 * Update prompts: on Android 12+ the session asks for
 * `USER_ACTION_NOT_REQUIRED`. Android still shows its own confirm screen on
 * the first update (installed from a browser, adb, Obtainium or F-Droid),
 * when its install conditions are not met, and for the one-time "install
 * unknown apps" switch; a self-update only skips the installer-of-record
 * check. Whenever Android does want the user, the status arrives as
 * `pending_user_action` and its confirm screen is launched.
 *
 * The status broadcast receiver is registered NOT_EXPORTED on every API
 * level, the session's PendingIntent is package-scoped, carries a per-
 * session nonce, and only a confirm screen resolving to a system app is
 * started, so no other app can redirect an install intent through this one.
 */
class AppUpdater(
    private val activity: Activity,
    private val channel: MethodChannel,
    private val worker: ExecutorService,
    private val main: Handler,
) {
    private var receiverRegistered = false
    @Volatile
    private var sessionNonce: String? = null
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            // Only a status carrying the current session's nonce counts; a
            // missing status is never read as PENDING_USER_ACTION (-1).
            if (intent.getStringExtra(EXTRA_NONCE) != sessionNonce) return
            val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, Int.MIN_VALUE)
            val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
            when (status) {
                PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                    @Suppress("DEPRECATION")
                    val confirm = if (Build.VERSION.SDK_INT >= 33) {
                        intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                    } else {
                        intent.getParcelableExtra(Intent.EXTRA_INTENT) as Intent?
                    }
                    when {
                        confirm == null -> send("failure", "no confirm screen")
                        !isSystemInstaller(confirm) ->
                            send("failure", "untrusted confirm screen")
                        else -> try {
                            activity.startActivity(confirm)
                            send("pending_user_action", null)
                        } catch (e: Exception) {
                            send("failure", e.message)
                        }
                    }
                }
                PackageInstaller.STATUS_SUCCESS -> send("success", null)
                PackageInstaller.STATUS_FAILURE_ABORTED -> send("aborted", message)
                else -> send("failure", message)
            }
        }
    }

    /** True when [confirm] resolves to a system app other than this one. */
    private fun isSystemInstaller(confirm: Intent): Boolean {
        @Suppress("DEPRECATION")
        val info = activity.packageManager
            .resolveActivity(confirm, PackageManager.MATCH_DEFAULT_ONLY)
            ?.activityInfo ?: return false
        if (info.packageName == activity.packageName) return false
        val flags = info.applicationInfo?.flags ?: 0
        return flags and ApplicationInfo.FLAG_SYSTEM != 0
    }

    private fun send(status: String, message: String?) {
        channel.invokeMethod("installStatus", mapOf("status" to status, "message" to message))
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "abis" -> result.success(Build.SUPPORTED_ABIS.toList())
            "canInstall" -> result.success(activity.packageManager.canRequestPackageInstalls())
            "openInstallSettings" -> try {
                activity.startActivity(
                    Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:${activity.packageName}"),
                    ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                result.success(true)
            } catch (e: Exception) {
                result.success(false)
            }
            "install" -> {
                val path = call.argument<String>("path")
                if (path == null || !File(path).isFile) {
                    result.error("unreadable", "No file to install", null)
                    return
                }
                worker.execute {
                    val error = try {
                        install(File(path))
                    } catch (e: Throwable) {
                        Pair("failed", e.message)
                    }
                    main.post {
                        if (error == null) {
                            result.success(null)
                        } else {
                            result.error(error.first, error.second, null)
                        }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    /** Returns null once committed, else (error code, message). */
    private fun install(file: File): Pair<String, String?>? {
        val pm = activity.packageManager
        if (!pm.canRequestPackageInstalls()) return Pair("not_permitted", null)
        checkArchive(file.absolutePath)?.let { return it }

        registerReceiver()
        val installer = pm.packageInstaller
        // Old unfinished sessions of ours would only hold space.
        for (s in installer.mySessions) {
            try {
                installer.abandonSession(s.sessionId)
            } catch (e: Exception) {
                // Already gone.
            }
        }
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(activity.packageName)
        params.setSize(file.length())
        if (Build.VERSION.SDK_INT >= 31) {
            params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        if (Build.VERSION.SDK_INT >= 34) {
            params.setRequestUpdateOwnership(true)
        }
        val id = installer.createSession(params)
        try {
            installer.openSession(id).use { session ->
                session.openWrite("base.apk", 0, file.length()).use { out ->
                    file.inputStream().use { it.copyTo(out) }
                    session.fsync(out)
                }
                val nonce = UUID.randomUUID().toString()
                sessionNonce = nonce
                val intent = Intent(ACTION_STATUS)
                    .setPackage(activity.packageName)
                    .putExtra(EXTRA_NONCE, nonce)
                // MUTABLE only on 31+: PackageInstaller fills in the status
                // extras through the PendingIntent there.
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    (if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0)
                val pending = PendingIntent.getBroadcast(activity, id, intent, flags)
                session.commit(pending.intentSender)
            }
        } catch (e: Throwable) {
            try {
                installer.abandonSession(id)
            } catch (ignored: Exception) {
                // Already gone.
            }
            return Pair("failed", e.message)
        }
        return null
    }

    /**
     * Same package, newer version, same signing certificate (or the APK's
     * rotation lineage contains ours). Null when fine, else (code, message).
     */
    @Suppress("DEPRECATION")
    private fun checkArchive(path: String): Pair<String, String?>? {
        val pm = activity.packageManager
        val flags = if (Build.VERSION.SDK_INT >= 28) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        val archive: PackageInfo = pm.getPackageArchiveInfo(path, flags)
            ?: return Pair("unreadable", "Not an APK")
        val installed: PackageInfo = pm.getPackageInfo(activity.packageName, flags)
        if (archive.packageName != activity.packageName) {
            return Pair("signature_mismatch", "Different app: ${archive.packageName}")
        }
        val newer = if (Build.VERSION.SDK_INT >= 28) {
            archive.longVersionCode > installed.longVersionCode
        } else {
            archive.versionCode > installed.versionCode
        }
        if (!newer) return Pair("not_newer", null)

        val same = if (Build.VERSION.SDK_INT >= 28) {
            val a = archive.signingInfo
            val i = installed.signingInfo
            if (a == null || i == null) {
                // Some Android 9 builds return a null signingInfo; the
                // deprecated list still answers there and fails safe.
                legacySameCertificate(path)
            } else {
                val archiveNow = a.apkContentsSigners.map(::fingerprint).toSet()
                val installedNow = i.apkContentsSigners.map(::fingerprint).toSet()
                val archiveHistory = if (a.hasPastSigningCertificates()) {
                    a.signingCertificateHistory.map(::fingerprint).toSet()
                } else {
                    emptySet()
                }
                archiveNow == installedNow ||
                    (archiveHistory.isNotEmpty() && archiveHistory.containsAll(installedNow))
            }
        } else {
            val a = archive.signatures?.map(::fingerprint)?.toSet() ?: emptySet()
            val i = installed.signatures?.map(::fingerprint)?.toSet() ?: emptySet()
            a.isNotEmpty() && a == i
        }
        return if (same) null else Pair("signature_mismatch", "Signing certificate differs")
    }

    /** The pre-28 comparison, for archives whose signingInfo is null. */
    @Suppress("DEPRECATION")
    private fun legacySameCertificate(path: String): Boolean {
        val pm = activity.packageManager
        val a = pm.getPackageArchiveInfo(path, PackageManager.GET_SIGNATURES)
            ?.signatures?.map(::fingerprint)?.toSet() ?: emptySet()
        val i = pm.getPackageInfo(activity.packageName, PackageManager.GET_SIGNATURES)
            ?.signatures?.map(::fingerprint)?.toSet() ?: emptySet()
        return a.isNotEmpty() && a == i
    }

    private fun fingerprint(sig: Signature): String =
        MessageDigest.getInstance("SHA-256").digest(sig.toByteArray())
            .joinToString("") { "%02x".format(it) }

    private fun registerReceiver() {
        if (receiverRegistered) return
        // NOT_EXPORTED on every API level (androidx applies the pre-33
        // fallback): no other app can inject a status broadcast.
        ContextCompat.registerReceiver(
            activity,
            receiver,
            IntentFilter(ACTION_STATUS),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        receiverRegistered = true
    }

    fun dispose() {
        if (receiverRegistered) {
            try {
                activity.unregisterReceiver(receiver)
            } catch (e: Exception) {
                // Already gone.
            }
            receiverRegistered = false
        }
    }

    companion object {
        private const val ACTION_STATUS = "toasty.stash.UPDATE_STATUS"
        private const val EXTRA_NONCE = "toasty.stash.UPDATE_NONCE"
    }
}
