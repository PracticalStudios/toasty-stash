import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;

import '../domain/app_update.dart';

/// Why an update step failed; the About row words each in plain language.
enum UpdateFailure {
  offline,
  service,
  noRelease,
  noAsset,
  download,
  signature,
  notNewer,
  install,
}

/// Thrown by the service; carries the [UpdateFailure].
class UpdateException implements Exception {
  const UpdateException(this.failure, [this.detail]);
  final UpdateFailure failure;
  final String? detail;
  @override
  String toString() => 'UpdateException($failure, $detail)';
}

/// What a check found.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

final class UpdateUpToDate extends UpdateCheckResult {
  const UpdateUpToDate(this.installed);
  final AppVersion installed;
}

final class UpdateAvailable extends UpdateCheckResult {
  const UpdateAvailable(this.release);
  final UpdateRelease release;
}

/// Lets the user stop a download. [cancel] also fires the abort hook the
/// running download registered, so a stalled stream ends at once.
class UpdateCancelToken {
  bool _cancelled = false;
  void Function()? _abort;
  bool get isCancelled => _cancelled;
  void cancel() {
    _cancelled = true;
    _abort?.call();
  }
}

/// Asks GitHub for the latest stable release (only when called, D103 Q2 C)
/// and downloads its APK into the app's private cache folder (no storage
/// permission). A download goes to `<name>.part` and resumes with a `Range`
/// request after a drop; a finished file is renamed and checked (size, and
/// SHA-256 when the API gave a digest).
class UpdateService {
  UpdateService({
    required this.repo,
    required this.abis,
    required this.cacheDir,
    http.Client Function()? clientFactory,
    this.timeout = const Duration(seconds: 15),
    this.inactivityTimeout = const Duration(seconds: 30),
  }) : _clientFactory = clientFactory ?? http.Client.new;

  /// `owner/name` of the public repository.
  final String repo;

  /// The phone's ABIs, most preferred first (empty: universal APK).
  final Future<List<String>> Function() abis;

  /// App-private folder (cache); files live in its `updates` subfolder.
  final Future<Directory> Function() cacheDir;

  final http.Client Function() _clientFactory;
  final Duration timeout;

  /// A download that sends no bytes for this long is treated as failed
  /// (its `.part` is kept, so a retry resumes).
  final Duration inactivityTimeout;

  /// Hosts a release APK may come from. github.com serves the asset and
  /// redirects to one of GitHub's asset CDNs.
  static const Set<String> allowedDownloadHosts = <String>{
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  /// Hard ceiling on a downloaded APK, whatever the release JSON claims.
  static const int maxDownloadBytes = 200 * 1024 * 1024;

  Uri get latestUri =>
      Uri.parse('https://api.github.com/repos/$repo/releases/latest');

  Future<Directory> _dir() async {
    final Directory d = Directory('${(await cacheDir()).path}/updates');
    if (!d.existsSync()) d.createSync(recursive: true);
    return d;
  }

  /// One GET of `releases/latest`, compared with [installed].
  Future<UpdateCheckResult> check(AppVersion installed) async {
    final http.Client client = _clientFactory();
    try {
      final http.Response res = await client
          .get(
            latestUri,
            headers: <String, String>{
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'ToastyStash/$installed',
            },
          )
          .timeout(timeout);
      if (res.statusCode == 404) {
        // `releases/latest` answers 404 while no release is published.
        throw const UpdateException(UpdateFailure.noRelease, 'HTTP 404');
      }
      if (res.statusCode != 200) {
        throw UpdateException(UpdateFailure.service, 'HTTP ${res.statusCode}');
      }
      return await parseLatest(res.body, installed);
    } on UpdateException {
      rethrow;
    } on TimeoutException {
      throw const UpdateException(UpdateFailure.offline, 'timeout');
    } on SocketException catch (e) {
      throw UpdateException(UpdateFailure.offline, e.message);
    } on http.ClientException catch (e) {
      throw UpdateException(UpdateFailure.offline, e.message);
    } on FormatException catch (e) {
      throw UpdateException(UpdateFailure.service, e.message);
    } finally {
      client.close();
    }
  }

  /// Turns the API's JSON into a result. Drafts, prereleases and tags that
  /// are not versions read as "no newer release" (stable only, D103 Q5 A).
  Future<UpdateCheckResult> parseLatest(
    String body,
    AppVersion installed,
  ) async {
    final Object? json = jsonDecode(body);
    if (json is! Map<String, Object?>) {
      throw const UpdateException(UpdateFailure.service, 'not an object');
    }
    final String tag = '${json['tag_name'] ?? ''}';
    final AppVersion? v = AppVersion.tryParse(tag);
    if (v == null ||
        v.isPrerelease ||
        json['draft'] == true ||
        json['prerelease'] == true) {
      return UpdateUpToDate(installed);
    }
    if (!v.isNewerThan(installed)) return UpdateUpToDate(installed);
    final Object? rawAssets = json['assets'];
    final List<UpdateAsset> assets = <UpdateAsset>[
      if (rawAssets is List)
        for (final Object? a in rawAssets)
          if (a is Map<String, Object?> &&
              a['name'] is String &&
              sanitizeUpdateFileName(a['name']! as String) != null &&
              a['browser_download_url'] is String)
            UpdateAsset(
              name: a['name']! as String,
              url: a['browser_download_url']! as String,
              size: a['size'] is int ? a['size']! as int : null,
              sha256: _digest(a['digest']),
            ),
    ];
    List<String> phoneAbis;
    try {
      phoneAbis = await abis();
    } catch (_) {
      phoneAbis = const <String>[];
    }
    final UpdateAsset? asset = pickAsset(assets, phoneAbis);
    if (asset == null) throw const UpdateException(UpdateFailure.noAsset);
    return UpdateAvailable(UpdateRelease(version: v, tag: tag, asset: asset));
  }

  static String? _digest(Object? d) {
    if (d is! String) return null;
    final String s = d.toLowerCase();
    return s.startsWith('sha256:') && s.length == 71 ? s.substring(7) : null;
  }

  Future<File> _finalFile(UpdateRelease r) async =>
      File('${(await _dir()).path}/${updateFileName(r)}');

  /// Downloads the release's APK (resuming a `.part` file) and returns the
  /// finished file; a file already complete is reused. [onProgress] gets
  /// (received bytes, total bytes or null). The URL must be https on a GitHub
  /// host, redirects included. Cancelling aborts the stream at once, keeps
  /// the `.part` and returns null; a dropped or stalled connection keeps it
  /// for the next try.
  Future<File?> download(
    UpdateRelease r, {
    void Function(int received, int? total)? onProgress,
    UpdateCancelToken? cancel,
  }) async {
    final File done = await _finalFile(r);
    if (done.existsSync() && await _valid(done, r.asset)) {
      onProgress?.call(done.lengthSync(), done.lengthSync());
      return done;
    }
    if (done.existsSync()) done.deleteSync();
    if (r.asset.size != null && r.asset.size! > maxDownloadBytes) {
      throw const UpdateException(UpdateFailure.download, 'too large');
    }
    final File part = File('${done.path}.part');
    int have = part.existsSync() ? part.lengthSync() : 0;
    if (have > maxDownloadBytes ||
        (r.asset.size != null && have > r.asset.size!)) {
      part.deleteSync();
      have = 0;
    }
    if (cancel?.isCancelled ?? false) return null;
    final http.Client client = _clientFactory();
    cancel?._abort = client.close;
    IOSink? sink;
    try {
      final http.Request req = http.Request('GET', Uri.parse(r.asset.url))
        ..headers['User-Agent'] = 'ToastyStash/${r.version}';
      if (have > 0) req.headers['Range'] = 'bytes=$have-';
      final http.StreamedResponse res = await _send(client, req);
      if (res.statusCode == 416) {
        // The server has no more bytes than we do: verify what we have.
        await res.stream.drain<void>();
        if (part.existsSync() && await _valid(part, r.asset)) {
          part.renameSync(done.path);
          return done;
        }
        if (part.existsSync()) part.deleteSync();
        throw const UpdateException(UpdateFailure.download, 'range');
      }
      if (res.statusCode != 200 && res.statusCode != 206) {
        await res.stream.drain<void>();
        throw UpdateException(UpdateFailure.download, 'HTTP ${res.statusCode}');
      }
      final bool resumed = res.statusCode == 206 && have > 0;
      if (resumed &&
          !_contentRangeMatches(
            res.headers['content-range'],
            have,
            r.asset.size,
          )) {
        await res.stream.drain<void>();
        if (part.existsSync()) part.deleteSync();
        throw const UpdateException(UpdateFailure.download, 'content-range');
      }
      if (!resumed) have = 0;
      final int? total = res.contentLength != null
          ? res.contentLength! + have
          : r.asset.size;
      sink = part.openWrite(mode: resumed ? FileMode.append : FileMode.write);
      int received = have;
      bool tooLarge = false;
      onProgress?.call(received, total);
      await for (final List<int> chunk in res.stream.timeout(
        inactivityTimeout,
      )) {
        if (cancel?.isCancelled ?? false) break;
        final int next = received + chunk.length;
        final int cap = r.asset.size ?? maxDownloadBytes;
        if (next > cap || next > maxDownloadBytes) {
          tooLarge = true;
          break;
        }
        sink.add(chunk);
        received = next;
        onProgress?.call(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      // The .part is kept so a retry resumes where this one stopped.
      if (cancel?.isCancelled ?? false) return null;
      if (tooLarge) {
        if (part.existsSync()) part.deleteSync();
        throw const UpdateException(UpdateFailure.download, 'too large');
      }
      if (!await _valid(part, r.asset)) {
        part.deleteSync();
        throw const UpdateException(UpdateFailure.download, 'size or hash');
      }
      part.renameSync(done.path);
      return done;
    } on UpdateException {
      rethrow;
    } on TimeoutException {
      if (cancel?.isCancelled ?? false) return null;
      throw const UpdateException(UpdateFailure.download, 'timeout');
    } on SocketException catch (e) {
      if (cancel?.isCancelled ?? false) return null;
      throw UpdateException(UpdateFailure.download, e.message);
    } on http.ClientException catch (e) {
      if (cancel?.isCancelled ?? false) return null;
      throw UpdateException(UpdateFailure.download, e.message);
    } on FileSystemException catch (e) {
      if (cancel?.isCancelled ?? false) return null;
      throw UpdateException(UpdateFailure.download, e.message);
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
      cancel?._abort = null;
      client.close();
    }
  }

  /// Sends [req], following at most five redirects, and refuses any URL that
  /// is not https on [allowedDownloadHosts]. A client that follows redirects
  /// on its own hides the hop chain, so they are walked by hand.
  Future<http.StreamedResponse> _send(
    http.Client client,
    http.Request req,
  ) async {
    http.Request current = req;
    for (int hops = 0; ; hops++) {
      if (current.url.scheme != 'https' ||
          !allowedDownloadHosts.contains(current.url.host.toLowerCase())) {
        throw UpdateException(
          UpdateFailure.download,
          'blocked host ${current.url.host}',
        );
      }
      current.followRedirects = false;
      final http.StreamedResponse res = await client
          .send(current)
          .timeout(timeout);
      final String? location = res.headers['location'];
      if (res.statusCode < 300 || res.statusCode >= 400 || location == null) {
        return res;
      }
      await res.stream.drain<void>();
      if (hops >= 5) {
        throw const UpdateException(
          UpdateFailure.download,
          'too many redirects',
        );
      }
      current = http.Request('GET', current.url.resolve(location))
        ..headers.addAll(req.headers);
    }
  }

  /// True when a 206 reply starts exactly at [have] and, when the release
  /// declared a size, also claims that total.
  static bool _contentRangeMatches(String? header, int have, int? size) {
    final RegExpMatch? m = header == null
        ? null
        : RegExp(r'^bytes\s+(\d+)-(\d+)/(\d+|\*)$').firstMatch(header.trim());
    if (m == null) return false;
    if (int.tryParse(m[1]!) != have) return false;
    final String total = m[3]!;
    return size == null || total == '*' || int.tryParse(total) == size;
  }

  /// Size matches (when known) and SHA-256 matches (when known).
  Future<bool> _valid(File f, UpdateAsset a) async {
    if (f.lengthSync() > maxDownloadBytes) return false;
    if (a.size != null && f.lengthSync() != a.size) return false;
    if (a.sha256 != null) {
      final crypto.Digest d = await crypto.sha256.bind(f.openRead()).first;
      if (d.toString() != a.sha256) return false;
    }
    return true;
  }

  /// Deletes every downloaded or partial file (after cancel or a failed
  /// install).
  Future<void> clear() async {
    try {
      final Directory d = await _dir();
      for (final FileSystemEntity e in d.listSync()) {
        if (e is File) e.deleteSync();
      }
    } catch (_) {}
  }

  /// Deletes files of releases not newer than [installed] (what was
  /// installed no longer needs its APK).
  Future<void> clearInstalled(AppVersion installed) async {
    try {
      final Directory d = await _dir();
      for (final FileSystemEntity e in d.listSync()) {
        if (e is! File) continue;
        final String name = e.uri.pathSegments.last;
        final RegExpMatch? m = RegExp(r'^ToastyStash-(\d+\.\d+\.\d+)-')
            .firstMatch(name);
        final AppVersion? v = AppVersion.tryParse(m?[1]);
        if (v == null || !v.isNewerThan(installed)) e.deleteSync();
      }
    } catch (_) {}
  }
}
