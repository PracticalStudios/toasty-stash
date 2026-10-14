# R8 keep rules for the release build (R29). Flutter's own rules and the
# plugins' consumer rules (workmanager / androidx.work, video_player /
# media3, flutter_secure_storage, webview_flutter, ...) are added
# automatically; these cover the app's own code.
#
# Dart code (drift, graphql codegen, JSON) is AOT-compiled and not touched
# by R8; sqlite3 is loaded through Dart FFI, not JNI.

# MainActivity hosts the app's platform channels (photo_picker, display,
# network, audio, links, files). The manifest keeps the class itself; keep
# its members unrenamed too so the high-refresh-rate request (D37:
# requestHighestRefreshRate, in every build type) and the channel handlers
# stay recognisable in the release dex and stack traces.
-keep class toasty.stash.MainActivity { *; }

# Readable stack traces from release builds.
-keepattributes SourceFile,LineNumberTable
