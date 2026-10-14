import 'dart:async';

import 'package:http/http.dart' as http;

import 'origin_scoped_get.dart';

/// What one failed image load means for the picture (media rework R3).
///
/// * [cancelled]: stopped because nothing wanted it any more (or it was
///   given up by its own caller). Never a failure: a picture still on
///   screen asks again.
/// * [dead]: the loader was closed (server switch, logout). No retry; a
///   new loader brings new providers.
/// * [transient]: anything that may work later (timeouts, transport
///   errors, 5xx, 401/403/429, a 404/410 from another host, errors thrown
///   while resolving). Retried on a lane ([RetryLane]).
/// * [broken]: the file arrives but can't be shown (undecodable, or over
///   the size cap). Retried a few times at most, then left alone.
/// * [gone]: confirmed gone: a fresh 404/410 from the session's own
///   server. Never retried on a timer (D150: nothing is shown either).
enum MediaOutcome { cancelled, dead, transient, broken, gone }

/// A non-2xx, non-redirect answer to an image request.
///
/// Still an [http.ClientException] with the message `HTTP <code>`, so
/// callers that read the old message keep working until they move to
/// [mediaOutcomeOf].
class ImageHttpStatus extends http.ClientException {
  ImageHttpStatus(
    this.code,
    Uri finalUrl, {
    required this.sessionOrigin,
    this.retryAfter,
  }) : super('HTTP $code', finalUrl);

  final int code;

  /// The answer came from the session's own server (after redirects).
  final bool sessionOrigin;

  /// The server's `Retry-After`, when it sent one in seconds.
  final Duration? retryAfter;

  Uri get finalUrl => uri!;
}

/// The loader was closed (R06): nothing is delivered or cached.
class ImageLoaderClosed extends StateError {
  ImageLoaderClosed() : super('image loader closed');
}

/// Why a file counts as [MediaOutcome.broken].
enum BrokenReason { undecodable, oversize }

/// A load refused without a request because the file is known to be
/// broken at its retry cap, or known gone (R4a): the loader answers with
/// this (broken) or an [ImageHttpStatus] (gone) at once.
class ImageBroken implements Exception {
  const ImageBroken(this.url, this.reason);
  final Uri url;
  final BrokenReason reason;

  @override
  String toString() => 'ImageBroken(${url.path}, ${reason.name})';
}

/// A fetch given up: nothing wants the picture any more (or its own
/// caller's token fired).
class ImageFetchCancelled implements Exception {
  const ImageFetchCancelled(this.url);
  final Uri url;

  @override
  String toString() => 'ImageFetchCancelled(${url.path})';
}

/// Sorts an image load error into an outcome (R3). O(1).
MediaOutcome mediaOutcomeOf(Object error) {
  if (error is ImageFetchCancelled) return MediaOutcome.cancelled;
  if (error is http.RequestAbortedException) return MediaOutcome.cancelled;
  if (error is ImageLoaderClosed) return MediaOutcome.dead;
  if (error is ImageBroken) return MediaOutcome.broken;
  if (error is ResponseTooLargeException) return MediaOutcome.broken;
  if (error is ImageHttpStatus) {
    final int c = error.code;
    if ((c == 404 || c == 410) && error.sessionOrigin) {
      return MediaOutcome.gone;
    }
    return MediaOutcome.transient;
  }
  return MediaOutcome.transient;
}

/// Retry schedule of a transient failure (R4a).
enum RetryLane { fast, slow, connection }

/// The lane for a [MediaOutcome.transient] [error]. [beforeHeaders]: the
/// failure happened before the final response headers arrived.
/// [serverErrors]: own-server 5xx answers counted so far for the URL.
RetryLane retryLaneOf(
  Object error, {
  required bool beforeHeaders,
  int serverErrors = 0,
  int slowAfterServerErrors = 6,
}) {
  if (error is ImageHttpStatus) {
    final int c = error.code;
    if (c == 401 || c == 403 || c == 429) return RetryLane.slow;
    if (c == 404 || c == 410) return RetryLane.slow; // foreign host
    if (c >= 500 && error.sessionOrigin) {
      return serverErrors >= slowAfterServerErrors
          ? RetryLane.slow
          : RetryLane.fast;
    }
    return RetryLane.fast;
  }
  // A broken redirect chain is about this URL, not the network: it must
  // never become the shared connection probe (review P3-3).
  if (error is RedirectException) return RetryLane.fast;
  // A timeout (first byte, idle, too slow) means the server is up but slow
  // on this URL: its own fast lane (N2-9), never the shared probe.
  if (error is TimeoutException) return RetryLane.fast;
  // Connection refused, DNS failure, reset before any byte: the server
  // (or the network) is down, not this URL.
  if (beforeHeaders) return RetryLane.connection;
  return RetryLane.fast;
}
