import '../../../core/result.dart';
import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/server_address.dart';
import '../../../l10n/app_localizations.dart';
import 'setup_state.dart';

/// The supported server range in words ("v0.30.0 or newer").
String supportedStashRange(AppLocalizations l) =>
    l.connectionSupportedRange(kMinimumStashVersion);

/// The message for a server whose version cannot be used: its own sentence
/// when no version was reported, else the found text with the range.
String unreadableVersionText(AppLocalizations l, String? serverVersion) =>
    serverVersion == null || serverVersion.trim().isEmpty
    ? l.connectionNoVersionBody(supportedStashRange(l))
    : l.connectionResultUnsupportedBody(serverVersion, supportedStashRange(l));

/// The plain-words message for [problem], shown inline on its step.
String setupProblemText(AppLocalizations l, SetupProblem problem) =>
    switch (problem) {
      AddressProblem(:final problem) => addressProblemText(l, problem),
      CleanAddressProblem(:final rejected) => cleanProblemText(l, rejected),
      NothingAnsweredProblem(:final failure) => connectionFailureText(
        l,
        failure,
      ),
      NotStashProblem(:final host, :final router, :final noStashAtRoot) =>
        router
            ? l.landingStatusNotStashRouter(host)
            : noStashAtRoot
            ? l.setupStashNotFoundFolder
            : l.landingStatusNotStashPort,
      SslRequiredProblem(:final redirectTo) =>
        redirectTo != null ? l.setupRedirectsHttpsTitle : l.setupSslRequired,
      UnsupportedVersionProblem(:final serverVersion) =>
        unreadableVersionText(l, serverVersion),
      ConnectionProblem(:final failure) => connectionFailureText(l, failure),
      ProxyProblem(:final failure) => proxyFailureText(l, failure),
      CertificateDeclinedProblem() => l.setupCertificateDeclined,
      CleartextBlockedProblem() => l.connectionUnencryptedBlocked,
      CredentialsMissingProblem() => l.setupCredentialsMissing,
      CredentialsRejectedProblem() => l.connectionResultAuthRejectedBody,
      // Multi-address: the address is another saved server's (nothing saved).
      SaveProblem(
        failure: AddressSavedElsewhereFailure(:final serverName),
      ) =>
        l.addrSavedAs(serverName),
      SaveProblem(failure: AddressKeyNeededFailure()) => l.addrKeyNeeded,
      SaveProblem(failure: AddressNotProvenFailure()) => l.addrNotProven,
      SaveProblem() => l.connectionSaveFailed,
      ServerOfflineProblem() => l.serverSetupOffline,
      ServerSetupFailedProblem(:final failure) => l.serverSetupFailed(
        serverFailureText(l, failure),
      ),
      MigrationFailedProblem(:final message, :final failure) =>
        message != null && message.isNotEmpty
            ? l.serverMigrateFailed(message)
            : failure != null
            ? l.serverMigrateFailed(serverFailureText(l, failure))
            : l.serverMigrateFailedUnknown,
      FFmpegDownloadProblem() => l.serverSetupFFmpegFailed,
      LibraryFolderDuplicateProblem(:final path) =>
        l.serverSetupFolderDuplicate(path),
    };

/// A server-side failure of the setup or migration: the server's own words
/// when it gave a reason, else the plain connection text.
String serverFailureText(AppLocalizations l, Failure failure) =>
    failure is GraphQLValidationFailure && failure.message.isNotEmpty
    ? failure.message
    : connectionFailureText(l, failure);

String addressProblemText(AppLocalizations l, ServerAddressProblem p) =>
    switch (p) {
      ServerAddressProblem.empty => l.connectionUrlEmpty,
      ServerAddressProblem.invalid => l.connectionUrlInvalid,
      ServerAddressProblem.unsupportedScheme => l.connectionUrlScheme,
      ServerAddressProblem.containsCredentials => l.connectionUrlCredentials,
    };

/// Why the cleaner refused the input (D51.1), in plain words.
String cleanProblemText(AppLocalizations l, CleanRejected r) =>
    switch (r.problem) {
      CleanProblem.partial => l.landingStatusPartial,
      CleanProblem.numberOver255 => l.landingStatusOver255,
      CleanProblem.notWeb => l.landingStatusNotWeb(r.scheme ?? ''),
      CleanProblem.invalid => l.landingStatusInvalid,
      CleanProblem.badPort => l.landingStatusBadPort,
    };

/// An address that will be tried but likely isn't the PC (D51.1).
String cleanWarningText(AppLocalizations l, CleanWarning w) => switch (w) {
  CleanWarning.thisDevice => l.landingStatusThisDevice,
  CleanWarning.emulatorOnly => l.landingStatusEmulatorOnly,
};

/// Who refused and what to change, for a reverse proxy's refusal (D115).
String proxyFailureText(AppLocalizations l, ProxyFailure f) => switch (f.kind) {
  ProxyRefusal.signIn =>
    f.signInRejected ? l.proxyErrorSignInRejected : l.proxyErrorSignIn,
  ProxyRefusal.refused => l.proxyErrorRefused(f.status ?? 401),
  ProxyRefusal.blocked => l.proxyErrorBlocked(f.status ?? 403),
  ProxyRefusal.loginPage => l.proxyErrorLoginPage(f.loginHost ?? ''),
};

/// Which of Stash's network rules refused, in a few words.
String stashBlockedTitle(AppLocalizations l, StashBlockedFailure f) =>
    switch (f.block) {
      StashBlock.publicAccess => l.stashPublicBlockedTitle,
      StashBlock.untrustedProxy => l.stashUntrustedProxyTitle,
    };

/// The rule and its fix on the Stash server.
String stashBlockedText(AppLocalizations l, StashBlockedFailure f) =>
    switch (f.block) {
      StashBlock.publicAccess => l.stashPublicBlockedBody,
      StashBlock.untrustedProxy => l.stashUntrustedProxyBody,
    };

/// Why a connection failed, with the fix, in plain words.
String connectionFailureText(AppLocalizations l, Failure failure) =>
    switch (failure) {
      final ProxyFailure f => proxyFailureText(l, f),
      final StashBlockedFailure f => stashBlockedText(l, f),
      OfflineFailure() => l.connectionErrorOffline,
      TimeoutFailure() => l.connectionErrorTimeout,
      DnsFailure() => l.connectionErrorDns,
      TlsFailure() => l.connectionErrorTls,
      UnknownFailure() ||
      GraphQLValidationFailure() => l.connectionErrorNotStash,
      _ => l.connectionErrorGeneric,
    };
