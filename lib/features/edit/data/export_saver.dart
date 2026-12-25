import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../core/result.dart';
import '../../../data/connection/tls_trust.dart';
import '../../../data/media/origin_scoped_get.dart';

/// Platform channel of `MainActivity` for saving files (C13).
const String filesChannelName = 'toasty.stash/files';

/// Largest export the app downloads (a JSON zip; far above a large
/// library's size).
const int exportMaxBytes = 1024 * 1024 * 1024;

/// A saved export.
class ExportSaved {
  const ExportSaved({required this.name, required this.bytes});

  /// The file name offered to the user.
  final String name;
  final int bytes;
}

/// Saving an export the server prepared (C13): the zip at the download
/// URL is fetched with the session's key (origin-scoped, streamed to a
/// temporary file) and handed to the system "save to" picker, where the
/// user chooses the folder (Downloads, a cloud drive...). The temporary
/// file is deleted afterwards. The real implementation is
/// [SessionExportSaver]; tests pass fakes.
abstract class ExportSaver {
  /// `Ok(null)` when the user closed the picker without saving.
  Future<Result<ExportSaved?>> save(Uri url);
}

/// The file name for an export at [url]: its last path segment when it
/// looks like a file name, else `stash-export.zip`.
String exportFileName(Uri url) {
  final String last = url.pathSegments.isEmpty ? '' : url.pathSegments.last;
  final String safe = last.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  return safe.contains('.') && safe.length <= 120 ? safe : 'stash-export.zip';
}

/// [ExportSaver] over the active [ServerSession].
class SessionExportSaver implements ExportSaver {
  SessionExportSaver(
    this.session, {
    required this.client,
    required this.apiKey,
    this.channel = const MethodChannel(filesChannelName),
    Future<Directory> Function()? tempRoot,
  }) : _tempRoot = tempRoot ?? getTemporaryDirectory;

  final ServerSession session;
  final http.Client client;
  final Future<String?> Function() apiKey;
  final MethodChannel channel;
  final Future<Directory> Function() _tempRoot;

  @override
  Future<Result<ExportSaved?>> save(Uri url) async {
    final String name = exportFileName(url);
    File? file;
    try {
      final Directory dir = Directory('${(await _tempRoot()).path}/exports');
      await dir.create(recursive: true);
      file = File('${dir.path}/$name');
      final IOSink sink = file.openWrite();
      int bytes = 0;
      http.Response r;
      try {
        r = await getWithScopedRedirects(
          client,
          url,
          headersFor: _headersFor,
          idleTimeout: const Duration(seconds: 60),
          maxBytes: exportMaxBytes,
          onChunk: (List<int> c) {
            bytes += c.length;
            sink.add(c);
          },
        );
      } finally {
        await sink.close();
      }
      if (r.statusCode != 200) {
        return Err<ExportSaved?>(
          UnknownFailure('The export download answered ${r.statusCode}'),
        );
      }
      final String? saved = await channel.invokeMethod<String>(
        'saveAs',
        <String, Object?>{
          'path': file.path,
          'name': name,
          'mimeType': 'application/zip',
        },
      );
      return Ok<ExportSaved?>(
        saved == null ? null : ExportSaved(name: name, bytes: bytes),
      );
    } on PlatformException catch (e) {
      return Err<ExportSaved?>(UnknownFailure(e.message ?? e.code));
    } on MissingPluginException {
      return const Err<ExportSaved?>(
        CapabilityMissingFailure('Saving files needs Android'),
      );
    } catch (e) {
      return Err<ExportSaved?>(UnknownFailure('Export download failed: $e'));
    } finally {
      if (file != null) {
        try {
          if (file.existsSync()) await file.delete();
        } catch (_) {
          // The OS clears the cache folder anyway.
        }
      }
    }
  }

  Future<Map<String, String>> _headersFor(Uri url) async {
    if (!session.entities.media.isSessionOrigin(url)) {
      return const <String, String>{};
    }
    final String? key = await apiKey();
    return <String, String>{
      ...session.proxyHeaders.forUrl(url),
      if (key != null && key.isNotEmpty) 'ApiKey': key,
    };
  }
}

/// The active session's [ExportSaver]; null while no server is open.
final Provider<ExportSaver?> exportSaverProvider = Provider<ExportSaver?>((
  Ref ref,
) {
  final ServerSession? session = ref.watch(serverSessionProvider).value;
  if (session == null) return null;
  final http.Client client = ref.read(serverHttpClientFactoryProvider)(
    trust: trustFor(
      session.server.address.base,
      session.server.trustedCertSha256,
    ),
  );
  ref.onDispose(client.close);
  return SessionExportSaver(
    session,
    client: client,
    apiKey: () => session.keyWithheld
        ? Future<String?>.value()
        : ref
              .read(credentialStoreProvider)
              .readApiKey(session.server.id)
              .then((Result<String?> r) => r.valueOrNull),
  );
});
