/// Typed result for every repository/service boundary (ADR-02, ARCHITECTURE §5).
/// Callers must handle [Failure]; no undocumented exceptions cross layers.
sealed class Result<T> {
  const Result();
  R when<R>({required R Function(T) ok, required R Function(Failure) err}) =>
      switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };

  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  bool get isOk => this is Ok<T>;

  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  /// Maps the success value; failures pass through unchanged.
  Result<R> map<R>(R Function(T) transform) => switch (this) {
        Ok<T>(:final value) => Ok<R>(transform(value)),
        Err<T>(:final failure) => Err<R>(failure),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Typed failure taxonomy — every variant maps to visible recovery in
/// FEATURE-PARITY-MATRIX (handoff §6.5). Toast-only recovery is forbidden
/// for blocking workflows.
sealed class Failure {
  const Failure(this.message, [this.cause]);
  final String message;
  final Object? cause;

  /// Stable id for analytics-free diagnostics and tests.
  String get id => runtimeType.toString();
}

final class OfflineFailure extends Failure {
  const OfflineFailure([super.message = 'No network connection', super.cause]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Request timed out', super.cause])
    : neverSent = false;

  /// The connection never came up, so the request never left this device.
  const TimeoutFailure.neverSent([
    super.message = 'Request timed out',
    super.cause,
  ]) : neverSent = true;

  /// False: the server may have the request and may still carry it out.
  final bool neverSent;
}

final class DnsFailure extends Failure {
  const DnsFailure([super.message = 'Host not found', super.cause]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication required', super.cause]);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Not permitted', super.cause]);
}

/// Why a reverse proxy in front of the server refused a request (D115).
enum ProxyRefusal {
  /// The proxy asks for its own username and password (basic auth).
  signIn,

  /// The proxy refused the request (401): headers or sign-in wrong.
  refused,

  /// The proxy blocked the request (403).
  blocked,

  /// The proxy sent the app to a login page on another host (SSO).
  loginPage,
}

/// A reverse proxy, not Stash, refused the request (D115): the fix is the
/// server's proxy settings, never Stash's sign-in.
final class ProxyFailure extends Failure {
  const ProxyFailure(
    this.kind, {
    this.status,
    this.loginHost,
    this.signInRejected = false,
  }) : super('The proxy refused the request');
  final ProxyRefusal kind;

  /// [ProxyRefusal.signIn] after a proxy sign-in was sent: the proxy did
  /// not accept that username or password (D246 Q3), as opposed to none
  /// sent yet.
  final bool signInRejected;

  /// The HTTP status the proxy answered with.
  final int? status;

  /// The login page's host for [ProxyRefusal.loginPage].
  final String? loginHost;
}

/// Stash 0.32's network rules refused the request before any sign-in: the
/// fix is on the Stash server, so new credentials don't help.
enum StashBlock {
  /// A public address while Stash has no username and password (403).
  publicAccess,

  /// A reverse proxy that Stash doesn't trust (400).
  untrustedProxy,
}

/// Everywhere else it counts as the plain [ForbiddenFailure].
final class StashBlockedFailure extends ForbiddenFailure {
  const StashBlockedFailure(this.block) : super('Stash refused the request');
  final StashBlock block;
}

final class TlsFailure extends Failure {
  const TlsFailure([super.message = 'TLS/certificate error', super.cause]);
}

/// A TLS failure because the server showed another certificate than the
/// one the session trusts (D246 Q5): a pinned one that no longer matches,
/// or one the system no longer accepts. Never trusted by itself; the
/// recovery opens the certificate step, where only the user's tap trusts
/// the new one.
final class CertificateChangedFailure extends TlsFailure {
  const CertificateChangedFailure([
    super.message = 'The server certificate changed',
    super.cause,
  ]);
}

final class UnsupportedServerFailure extends Failure {
  const UnsupportedServerFailure(
      [super.message = 'Unsupported Stash server version', super.cause]);
}

final class CapabilityMissingFailure extends Failure {
  const CapabilityMissingFailure(
      [super.message = 'Server lacks this capability', super.cause]);
}

final class GraphQLValidationFailure extends Failure {
  const GraphQLValidationFailure(super.message, [super.cause]);
}

final class PartialDataFailure extends Failure {
  const PartialDataFailure(super.message,
      {this.affectedFields = const [], this.partialData});
  final List<String> affectedFields;

  /// Whatever arrived next to the GraphQL errors, already mapped to a domain
  /// model by the repository (never a generated GraphQL type). Null when the
  /// arrived data could not be mapped at all.
  final Object? partialData;
}

final class StaleEditFailure extends Failure {
  const StaleEditFailure(
      [super.message = 'Record changed on server; reload and retry', super.cause]);
}

sealed class MediaFailure extends Failure {
  const MediaFailure(super.message, [super.cause]);
}

final class MediaSourceFailure extends MediaFailure {
  const MediaSourceFailure([super.message = 'Media source unavailable', super.cause]);
}

/// The scene's video file is gone from the server's disk: Stash answers
/// its direct stream with 404 although the scene itself exists (moved or
/// deleted file, unplugged drive). A [MediaSourceFailure], so every
/// generic source-failure rule still applies; only the message differs.
final class MediaFileMissingFailure extends MediaSourceFailure {
  const MediaFileMissingFailure(
      [super.message = 'Video file missing on the server', super.cause]);
}

final class MediaDecodeFailure extends MediaFailure {
  const MediaDecodeFailure([super.message = 'Decoder failure', super.cause]);
}

final class MediaTrackFailure extends MediaFailure {
  const MediaTrackFailure([super.message = 'Track unavailable', super.cause]);
}

final class CacheCorruptFailure extends Failure {
  const CacheCorruptFailure([super.message = 'Local cache corrupted', super.cause]);
}

final class DiskFullFailure extends Failure {
  const DiskFullFailure([super.message = 'Device storage full', super.cause]);
}

final class JobFailure extends Failure {
  const JobFailure([super.message = 'Background job failed', super.cause]);
}

final class PartialDestructiveFailure extends Failure {
  const PartialDestructiveFailure(super.message, {this.succeeded = 0, this.failed = 0});
  final int succeeded;
  final int failed;
}

/// The owning server session was closed (server switch, delete, logout)
/// before the request finished; its response was dropped (ARCHITECTURE §3).
final class CancelledFailure extends Failure {
  const CancelledFailure(
      [super.message = 'Request cancelled because the server session closed',
      super.cause]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, [super.cause]);
}

/// The server at an address without a folder answered 404 for Stash's
/// GraphQL endpoint (D246 Q2): no Stash at the root. Stash itself never
/// answers 404 there, so Stash may run in a folder of that server.
/// Everywhere else it counts as the plain [UnknownFailure].
final class StashNotFoundAtRootFailure extends UnknownFailure {
  const StashNotFoundAtRootFailure([
    super.message = 'Server answered HTTP 404 at the root',
  ]);
}

/// Multi-address: a save was refused because another saved server already
/// has the address ([serverName] is that server's name). Nothing was
/// written. Everywhere else it counts as the plain [UnknownFailure].
final class AddressSavedElsewhereFailure extends UnknownFailure {
  const AddressSavedElsewhereFailure(this.serverName)
    : super('Another saved server has this address');

  final String serverName;
}

/// Multi-address (round 8): an edit to a marked address was refused because
/// the address could not be proven to be this server without its key.
/// Nothing was written. Everywhere else it counts as the plain
/// [UnknownFailure].
final class AddressKeyNeededFailure extends UnknownFailure {
  const AddressKeyNeededFailure()
    : super('This address is not proven to be this server');
}

/// Multi-address (round 9): the same refusal when a key WAS typed, so asking
/// for the key again would loop. Nothing was written.
final class AddressNotProvenFailure extends UnknownFailure {
  const AddressNotProvenFailure()
    : super('This address could not be proven to be this server');
}

