import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/connectivity.dart';
import '../../core/result.dart';
import '../../data/connection/connection_tester.dart';
import '../../data/graphql/schema_probe.dart';
import '../../data/models/server_info.dart';
import '../../features/feed/work/feed_background_provider.dart';
import '../../features/player/domain/stream_fallback.dart' show quietRetryDelay;
import '../../features/player/service/player_providers.dart';
import 'server_capabilities.dart';
import 'server_session.dart';
import 'session_providers.dart';

/// A saved server whose Stash is older than the minimum, or whose version
/// cannot be read (A9, D31).
class UnsupportedServerVersion {
  const UnsupportedServerVersion(this.version, {required this.tooOld});

  /// What the server reported; null for a build without a version.
  final String? version;

  /// Older than the minimum: the fix is updating the server.
  final bool tooOld;

  @override
  bool operator ==(Object other) =>
      other is UnsupportedServerVersion &&
      other.version == version &&
      other.tooOld == tooOld;

  @override
  int get hashCode => Object.hash(version, tooOld);
}

/// Re-checks a saved server's version against the minimum (B2-1, A9, D31).
/// The add / edit flow checks it once; a server downgraded below the oldest
/// supported release since then would otherwise open silently. There is no
/// upper limit: newer servers are assumed compatible.
///
/// Checked when a session opens (from the schema probe's `version` answer,
/// which every session reads anyway: no extra request) and again each
/// time the session comes back online after being offline (one `version`
/// query; a reconnect is when an upgrade most likely happened). No
/// polling. A version that can't be read keeps the last answer. When the
/// reconnect finds another version or build hash, the session's schema
/// probe and the capabilities are refreshed too (R10).
///
/// State: null when supported (or unknown yet), else what the shell shows.
class ServerVersionWatch extends Notifier<UnsupportedServerVersion?> {
  bool _away = false;
  Future<void>? _running;
  Timer? _capsTimer;
  int _capsAttempt = 0;

  @override
  UnsupportedServerVersion? build() {
    final ServerSession? session = ref.watch(serverSessionProvider).value;
    _running = null;
    _cancelCapsRetry();
    _capsAttempt = 0;
    if (session == null) return null;
    // D58.3: the For you database builds in the background from connect
    // on, whatever screen is open (the shell watches this for every
    // connected session). Listening keeps it alive; it never rebuilds us.
    ref.listen(feedIndexBackgroundProvider, (_, _) {});
    _away = session.connectivity.state != ConnectivityState.online;
    final StreamSubscription<ConnectivityState> sub = session
        .connectivity
        .changes
        .listen((ConnectivityState s) {
          if (s != ConnectivityState.online) {
            _away = true;
          } else if (_away) {
            _away = false;
            if (ref.exists(mediaRelayProvider) &&
                ref.read(mediaRelayProvider).hasError) {
              ref.invalidate(mediaRelayProvider);
            }
            unawaited(_check(session, reconnect: true));
          }
        });
    ref.onDispose(() {
      sub.cancel();
      _cancelCapsRetry();
    });
    // fireImmediately: capabilities that already failed before this
    // listen (a rebuild without a session change) still get a retry; the
    // single-timer guard in _scheduleCapsRetry prevents a double schedule.
    ref.listen(
      capabilitiesProvider,
      (_, _) => _capsSettled(session),
      fireImmediately: true,
    );
    scheduleMicrotask(() => unawaited(_check(session, reconnect: false)));
    return null;
  }

  Future<void> _check(ServerSession session, {required bool reconnect}) {
    final Future<void>? running = _running;
    if (running != null) return running;
    late final Future<void> started;
    started = _ask(session, reconnect: reconnect).whenComplete(() {
      if (identical(_running, started)) _running = null;
    });
    return _running = started;
  }

  Future<void> _ask(ServerSession session, {required bool reconnect}) async {
    if (!ref.mounted || session.isDisposed) return;
    ServerVersionInfo? info;
    if (!reconnect) {
      final Result<SchemaProbeResult> probe = await session.run(
        session.schemaProbe.ensure,
      );
      info = probe.valueOrNull?.version;
    }
    if (info == null) {
      final Result<ServerVersionInfo> version = await session.run(
        session.system.version,
      );
      info = version.valueOrNull;
    }
    if (info == null ||
        !ref.mounted ||
        session.isDisposed ||
        ref.read(serverSessionProvider).value != session) {
      return;
    }
    // R10: a server upgraded or downgraded while away gets its schema
    // probed again (same version and build hash: nothing is re-read), and
    // the capabilities derived from the old schema are rebuilt. A probe
    // that never finished (offline at start) is probed now instead: its
    // reconnect answer is reused, so the hidden features come back without
    // a restart. Any other failed capabilities are re-read too.
    if (reconnect) {
      final bool changed = await session.schemaProbe.revalidate(info);
      if (!ref.mounted ||
          session.isDisposed ||
          ref.read(serverSessionProvider).value != session) {
        return;
      }
      if (changed) {
        ref.invalidate(capabilitiesProvider);
      } else {
        final AsyncValue<Result<ServerCapabilities>?> caps = ref.read(
          capabilitiesProvider,
        );
        if (caps is AsyncData<Result<ServerCapabilities>?> &&
            caps.value is Err) {
          ref.invalidate(capabilitiesProvider);
        }
      }
    }
    state = switch (checkStashVersion(info.version)) {
      ConnectionUnsupportedVersion(:final serverVersion, :final tooOld) =>
        UnsupportedServerVersion(serverVersion, tooOld: tooOld),
      _ => null,
    };
    _capsSettled(session);
  }

  /// A freshly settled (or re-read) capabilities value: success stops the
  /// quiet retries, failure schedules the next one.
  void _capsSettled(ServerSession session) {
    if (!ref.mounted ||
        session.isDisposed ||
        ref.read(serverSessionProvider).value != session) {
      _cancelCapsRetry();
      return;
    }
    final AsyncValue<Result<ServerCapabilities>?> caps = ref.read(
      capabilitiesProvider,
    );
    if (caps is AsyncData<Result<ServerCapabilities>?>) {
      if (caps.value is Ok) {
        _capsAttempt = 0;
        _cancelCapsRetry();
      } else if (caps.value is Err) {
        _scheduleCapsRetry(session);
      }
    }
  }

  void _scheduleCapsRetry(ServerSession session) {
    if (_capsTimer?.isActive ?? false) return;
    if (!ref.mounted || session.isDisposed) return;
    // The shared quiet schedule (5/15/30/60 s, then every 60 s); no cap
    // here: it stops once the capabilities load.
    final Duration wait = quietRetryDelay(_capsAttempt);
    _capsTimer = Timer(wait, () {
      _capsTimer = null;
      if (!ref.mounted ||
          session.isDisposed ||
          ref.read(serverSessionProvider).value != session) {
        return;
      }
      final AsyncValue<Result<ServerCapabilities>?> caps = ref.read(
        capabilitiesProvider,
      );
      if (caps is! AsyncData<Result<ServerCapabilities>?> ||
          caps.value is! Err) {
        return;
      }
      _capsAttempt++;
      ref.invalidate(capabilitiesProvider);
    });
  }

  void _cancelCapsRetry() {
    _capsTimer?.cancel();
    _capsTimer = null;
  }
}

/// Non-null while the active server's Stash is older than the minimum or has
/// no readable version.
final NotifierProvider<ServerVersionWatch, UnsupportedServerVersion?>
serverVersionWatchProvider =
    NotifierProvider<ServerVersionWatch, UnsupportedServerVersion?>(
      ServerVersionWatch.new,
    );
