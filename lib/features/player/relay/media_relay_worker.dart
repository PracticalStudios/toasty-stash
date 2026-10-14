// The relay's worker isolate (ADR-08 Amendment 1): its start message,
// command messages, and the entry point that owns the loopback server and
// the upstream client for player traffic.
part of 'media_relay.dart';

/// Start message for the relay worker isolate.
class _WorkerConfig {
  const _WorkerConfig({
    required this.toMain,
    required this.sessionBase,
    required this.apiKey,
    required this.proxy,
    required this.token,
    required this.trust,
    required this.chunkSize,
    required this.maxRedirects,
    required this.maxManifestBytes,
    required this.startCache,
    required this.headBytes,
    required this.startLookupTimeout,
    required this.startRestTimeout,
    required this.trickleBytes,
    required this.trickleEvery,
  });

  final SendPort toMain;
  final Uri sessionBase;
  final String? apiKey;

  /// The server's proxy headers (D115), bound to its origin.
  final ProxyHeaders proxy;
  final String token;
  final CertificateTrustHook trust;
  final int chunkSize;
  final int maxRedirects;
  final int maxManifestBytes;

  /// Whether the main isolate has a start cache to ask (D44).
  final bool startCache;
  final int headBytes;
  final Duration startLookupTimeout;
  final Duration startRestTimeout;

  /// Read-ahead trickle past a cap (`media_relay_gate.dart`).
  final int trickleBytes;
  final Duration trickleEvery;
}

class _Ready {
  const _Ready(this.port, this.commands);
  final int port;
  final SendPort commands;
}

class _LogLine {
  const _LogLine(this.text);
  final String text;
}

class _StatsRequest {
  const _StatsRequest(this.reply);
  final SendPort reply;
}

class _CloseRequest {
  const _CloseRequest(this.reply);
  final SendPort reply;
}

/// Worker isolate: owns the loopback server and the upstream client used
/// for player traffic, so relaying never waits behind UI work on the main
/// isolate.
Future<void> _relayWorker(_WorkerConfig c) async {
  final HttpServer server =
      await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.autoCompress = false;
  final HttpClient client = createIoHttpClient(trust: c.trust)
    ..autoUncompress = false;
  final _StartClient? startClient = c.startCache
      ? _StartClient(c.toMain, lookupTimeout: c.startLookupTimeout)
      : null;
  final _RelayCore core = _RelayCore(
    client,
    sessionBase: c.sessionBase,
    apiKey: c.apiKey,
    proxy: c.proxy,
    codec: RelayUrlCodec(port: server.port, token: c.token),
    log: (String m) => c.toMain.send(_LogLine(m)),
    onHop: c.toMain.send,
    chunkSize: c.chunkSize,
    maxRedirects: c.maxRedirects,
    maxManifestBytes: c.maxManifestBytes,
    start: startClient,
    headBytes: c.headBytes,
    restTimeout: c.startRestTimeout,
    gates: _RelayGates(
      trickleBytes: c.trickleBytes,
      trickleEvery: c.trickleEvery,
    ),
  );
  server.listen(core.handle, onError: (Object e) {
    c.toMain.send(_LogLine('media relay listener error: ${e.runtimeType}'));
  });
  final ReceivePort commands = ReceivePort();
  c.toMain.send(_Ready(server.port, commands.sendPort));
  await for (final Object? msg in commands) {
    if (msg is _StartReply) {
      startClient?.onReply(msg);
    } else if (msg is _StartChunk) {
      startClient?.onChunk(msg);
    } else if (msg is _StartEnd) {
      startClient?.onEnd(msg);
    } else if (msg is _CapRequest) {
      core.gates.set(msg.tag, msg.cap);
    } else if (msg is _StatsRequest) {
      msg.reply.send(core.maxChunkWritten);
    } else if (msg is _CloseRequest) {
      await core.close();
      await server.close(force: true);
      msg.reply.send(true);
      commands.close();
    }
  }
}
