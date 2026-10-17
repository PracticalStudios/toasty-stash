import '../../../core/result.dart';
import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/connection_tester.dart';
import '../../../data/connection/proxy_check.dart';
import '../../../data/connection/server_address.dart';
import '../../../data/connection/server_probe.dart';
import '../../../data/connection/tls_trust.dart';
import 'server_wizard_state.dart';

/// The screens of the one-time server setup (owner finding O-F6), in the
/// order they can appear. Only [address], [checking] and [name] always
/// appear; the others only when the server needs them.
enum SetupStep {
  /// Server address, with the remembered suggestions (O-F4).
  address,

  /// Plain `http://` to a host outside the local network: explicit opt-in
  /// (E12).
  unencrypted,

  /// The app checks the server by itself and shows progress.
  checking,

  /// Self-signed certificate: trust it for this server only (A5).
  certificate,

  /// API key, or username and password (A3).
  credentials,

  /// Optional name, prefilled, then Done.
  name,

  // Server-setup branch (P5.6, A6): a fresh Stash whose `systemStatus` is
  // SETUP. Mirrors the web UI's setup wizard.

  /// Welcome + where the server keeps its config file.
  serverWelcome,

  /// Library folders, picked with the server's folder browser.
  serverLibrary,

  /// Database, generated, cache and blobs locations, blob storage.
  serverStorage,

  /// Everything that will be set up, then "Set up server".
  serverSummary,

  /// The setup is running (progress; cannot be left).
  serverRunning,

  /// The server is set up; optional ffmpeg download, then continue.
  serverReady,

  // Migration branch (A7): `systemStatus` is NEEDS_MIGRATION.

  /// Explanation, backup choice, then "Update database".
  migrate,

  /// The migration job is running (progress; cannot be left).
  migrating,
}

/// Steps that only show progress: never in the back history.
const Set<SetupStep> kProgressSteps = <SetupStep>{
  SetupStep.checking,
  SetupStep.serverRunning,
  SetupStep.migrating,
};

/// Username/password or API key on the credentials step.
enum AuthMode { apiKey, password }

/// What the user typed on the credentials step.
class SetupCredentials {
  const SetupCredentials({
    this.mode = AuthMode.apiKey,
    this.apiKey = '',
    this.username = '',
    this.password = '',
  });

  final AuthMode mode;
  final String apiKey;
  final String username;
  final String password;

  /// Nothing was entered for the chosen mode.
  bool get isEmpty =>
      mode == AuthMode.apiKey ? apiKey.trim().isEmpty : username.trim().isEmpty;
}

/// A problem shown inline on the step that caused it, in plain words.
sealed class SetupProblem {
  const SetupProblem();
}

/// The typed address was refused before anything was sent.
final class AddressProblem extends SetupProblem {
  const AddressProblem(this.problem);
  final ServerAddressProblem problem;
}

/// The forgiving cleaner refused the input (D51.1): partial address, a
/// number over 255, a non-web scheme, a bad port or junk.
final class CleanAddressProblem extends SetupProblem {
  const CleanAddressProblem(this.rejected);
  final CleanRejected rejected;
}

/// No candidate answered (D51.1). [suggestion] is the same host number on
/// the phone's own network when the address is in another range;
/// [offLocalNetwork] means the phone is on mobile data.
final class NothingAnsweredProblem extends SetupProblem {
  const NothingAnsweredProblem(
    this.host,
    this.failure, {
    this.suggestion,
    this.offLocalNetwork = false,
  });
  final String host;
  final Failure failure;
  final String? suggestion;
  final bool offLocalNetwork;
}

/// Something answered, but not like Stash (D51.1).
final class NotStashProblem extends SetupProblem {
  const NotStashProblem(
    this.host, {
    this.router = false,
    this.noStashAtRoot = false,
  });
  final String host;
  final bool router;

  /// The server answered 404 at an address without a folder (D246 Q2):
  /// Stash may run in a folder of it.
  final bool noStashAtRoot;
}

/// The server answered with "use https". [redirectTo] is the https
/// address it redirected to (D246 Q2), when it did.
final class SslRequiredProblem extends SetupProblem {
  const SslRequiredProblem({this.redirectTo});
  final ServerAddress? redirectTo;
}

/// A Stash version outside the supported range (D31).
final class UnsupportedVersionProblem extends SetupProblem {
  const UnsupportedVersionProblem(this.serverVersion, {this.tooOld = false});
  final String? serverVersion;

  /// Older than the minimum: the server needs an update.
  final bool tooOld;
}

/// The connection failed (offline, timeout, not Stash, ...).
final class ConnectionProblem extends SetupProblem {
  const ConnectionProblem(this.failure);
  final Failure failure;
}

/// A reverse proxy in front of the server refused the check (D115): the
/// fix is the proxy settings under Advanced on the address step.
final class ProxyProblem extends SetupProblem {
  const ProxyProblem(this.failure, {this.movedSignIn});
  final ProxyFailure failure;

  /// D246 Q3: the `user:pass@` typed in the address, moved to Proxy
  /// sign-in because the proxy asks for one (the screen fills the
  /// Advanced fields from it). Memory only, never stored or logged.
  final ({String username, String password})? movedSignIn;
}

/// The user declined the self-signed certificate.
final class CertificateDeclinedProblem extends SetupProblem {
  const CertificateDeclinedProblem();
}

/// Next on the unencrypted step without the opt-in.
final class CleartextBlockedProblem extends SetupProblem {
  const CleartextBlockedProblem();
}

/// Next on the credentials step with nothing entered.
final class CredentialsMissingProblem extends SetupProblem {
  const CredentialsMissingProblem();
}

/// The server refused the entered credentials.
final class CredentialsRejectedProblem extends SetupProblem {
  const CredentialsRejectedProblem();
}

/// Saving the server on this device failed.
final class SaveProblem extends SetupProblem {
  const SaveProblem(this.failure);
  final Failure failure;
}

/// A server-setup or migration action was not sent: the server can't be
/// reached (D12/O10: writes are blocked offline).
final class ServerOfflineProblem extends SetupProblem {
  const ServerOfflineProblem();
}

/// The server refused or failed the setup; a [GraphQLValidationFailure]
/// carries the server's own words.
final class ServerSetupFailedProblem extends SetupProblem {
  const ServerSetupFailedProblem(this.failure);
  final Failure failure;
}

/// The migration failed; [message] is the server's own text when the job
/// reported one.
final class MigrationFailedProblem extends SetupProblem {
  const MigrationFailedProblem({this.message, this.failure});
  final String? message;
  final Failure? failure;
}

/// The ffmpeg download could not be started.
final class FFmpegDownloadProblem extends SetupProblem {
  const FFmpegDownloadProblem(this.failure);
  final Failure failure;
}

/// A library folder that is already in the list.
final class LibraryFolderDuplicateProblem extends SetupProblem {
  const LibraryFolderDuplicateProblem(this.path);
  final String path;
}

/// Render state of one setup flow.
class SetupState {
  const SetupState({
    this.step = SetupStep.address,
    this.history = const <SetupStep>[SetupStep.address],
    this.forward = true,
    this.address,
    this.allowUnencrypted = false,
    this.trustedCertSha256,
    this.certificate,
    this.problem,
    this.success,
    this.suggestedName = '',
    this.saving = false,
    this.wizard,
    this.found,
    this.signInUsername,
    this.signInPassword,
    this.proxyReach,
  });

  /// What the proxy let through besides queries (D115), checked on every
  /// setup (D246 Q4); shown on the Connected screen.
  final ProxyReach? proxyReach;

  /// The step on screen.
  final SetupStep step;

  /// Steps the back arrow returns through (never holds [SetupStep.checking]).
  final List<SetupStep> history;

  /// The last move went forward (slides in from the end edge) or back.
  final bool forward;

  /// Parsed address once the address step was accepted.
  final ServerAddress? address;

  /// The user explicitly allowed plain `http://` to a public host (E12).
  final bool allowUnencrypted;

  /// Fingerprint the user trusted in this flow (or the saved one).
  final String? trustedCertSha256;

  /// Certificate waiting for a decision on the certificate step.
  final CertificateInfo? certificate;

  /// Inline problem of the current step.
  final SetupProblem? problem;

  /// The last check reached a supported Stash.
  final ConnectionSuccess? success;

  /// Name the name step starts with.
  final String suggestedName;

  final bool saving;

  /// The server-setup / migration branch, when the server needs it.
  final ServerWizardState? wizard;

  /// What the parallel probe found at [address] (D51.1): the summary above
  /// the sign-in and certificate steps names it.
  final ProbeFound? found;

  /// From a typed `user:pass@` (D51.1): pre-fills the sign-in step. Memory
  /// only, never stored or logged.
  final String? signInUsername;
  final String? signInPassword;

  /// The step before the current one, or null on the first step.
  SetupStep? get previous =>
      history.length > 1 ? history[history.length - 2] : null;

  SetupState copyWith({
    SetupStep? step,
    List<SetupStep>? history,
    bool? forward,
    ServerAddress? address,
    bool? allowUnencrypted,
    String? trustedCertSha256,
    CertificateInfo? certificate,
    SetupProblem? problem,
    ConnectionSuccess? success,
    String? suggestedName,
    bool? saving,
    ServerWizardState? wizard,
    ProbeFound? found,
    ProxyReach? proxyReach,
    bool clearProblem = false,
    bool clearCertificate = false,
  }) => SetupState(
    step: step ?? this.step,
    history: history ?? this.history,
    forward: forward ?? this.forward,
    address: address ?? this.address,
    allowUnencrypted: allowUnencrypted ?? this.allowUnencrypted,
    trustedCertSha256: trustedCertSha256 ?? this.trustedCertSha256,
    certificate: clearCertificate ? null : (certificate ?? this.certificate),
    problem: clearProblem ? null : (problem ?? this.problem),
    success: success ?? this.success,
    suggestedName: suggestedName ?? this.suggestedName,
    saving: saving ?? this.saving,
    wizard: wizard ?? this.wizard,
    found: found ?? this.found,
    signInUsername: signInUsername,
    signInPassword: signInPassword,
    proxyReach: proxyReach ?? this.proxyReach,
  );
}
