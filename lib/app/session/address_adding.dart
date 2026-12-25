import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gql/ast.dart' show DocumentNode;
import 'package:gql/language.dart' show parseString;
import 'package:http/http.dart' as http;

import '../../data/connection/raw_graphql.dart';
import '../../data/connection/server_address.dart';
import '../../data/connection/tls_trust.dart';
import '../../data/graphql/stash_client.dart' show NoRedirectHttpClient;
import 'server_identity.dart';
import 'session_providers.dart';

/// What the identity proof says about an address that may be a saved
/// server (multi-address, A6/A7).
enum AddressStanding {
  /// A remembered scene is there, unchanged: the same server.
  same,

  /// A remembered scene is there with other data: another Stash.
  different,

  /// Nothing to compare (no record, an empty library, a refused or older
  /// server, no remembered scene found). The user is asked, default No.
  unknown,
}

/// The result of [proveAddress].
class AddressProof {
  const AddressProof(
    this.standing, {
    this.check = const IdentityCheck(IdentityVerdict.unknown),
    this.sceneCount,
    this.phonePrefix,
  });

  final AddressStanding standing;
  final IdentityCheck check;

  /// Scenes the address reports; only read when [standing] is unknown.
  /// Null: could not be read.
  final int? sceneCount;

  /// The phone's /24 when the proof ran ("" : it changed while the proof ran).
  final String? phonePrefix;

  /// A strong "same": the only proof a merge may rest on (rule A).
  bool get isStrongSame =>
      standing == AddressStanding.same && check.isStrong;

  AddressProof withPrefix(String? prefix) => AddressProof(
    standing,
    check: check,
    sceneCount: sceneCount,
    phonePrefix: prefix,
  );

  /// The question "same server?" is worth asking when nothing could be
  /// compared and nothing says it is another server: an empty library at
  /// the address, or (review S1) a library with none of the remembered
  /// scenes but no scene older than them, which is also what the same Stash
  /// looks like after its oldest scenes were deleted. An address with a
  /// scene this server cannot have ([IdentityCheck.otherScenesThere]), one
  /// with no record to compare against is not asked about (the check just
  /// now reached the server). An unreadable count is not asked here either;
  /// only the keyless re-check of a marked address (round 7) asks it, as a
  /// plain question that defaults to No.
  bool get askIsFair =>
      standing == AddressStanding.unknown &&
      !check.otherScenesThere &&
      (sceneCount == 0 ||
          (sceneCount != null && check.rememberedScenes > 0));
}

/// RULE A (round 5): the one place that decides whether two saved servers
/// may be merged. Both must have a strong "same" proof at the address. A
/// weak, partial or unknown proof of either never offers a merge; it just
/// does not merge. Every flow (edit, add window, add-server offer, holder,
/// other-server loops) calls this before it offers or runs one.
bool mayMergeServers(AddressProof a, AddressProof b) =>
    a.isStrongSame && b.isStrongSame;

/// The /24 two proofs agree on, or `''` (nothing is confirmed) when they
/// differ or either could not read it.
String sharedProofPrefix(AddressProof a, AddressProof b) =>
    a.phonePrefix != null && a.phonePrefix == b.phonePrefix
        ? a.phonePrefix!
        : '';

/// Reads how many scenes the server at a target has (null when it cannot
/// be read). Replaced in tests.
final Provider<Future<int?> Function(ServerIdentityTarget)>
    sceneCountReaderProvider =
    Provider<Future<int?> Function(ServerIdentityTarget)>((Ref ref) {
  // Without a real identity probe (tests), nothing is sent for a count.
  if (ref.watch(serverIdentityProbeProvider) is NoServerIdentityProbe) {
    return (ServerIdentityTarget _) async => null;
  }
  final ServerHttpClientFactory factory =
      ref.watch(serverHttpClientFactoryProvider);
  return (ServerIdentityTarget target) async {
    final ServerAddress a = target.address;
    final http.Client client = NoRedirectHttpClient(
      factory(trust: trustFor(a.base, target.trustedCertSha256)),
    );
    try {
      final String? key = target.apiKey;
      final RawGraphQLResponse r = await postGraphQL(
        client: client,
        endpoint: a.graphqlEndpoint,
        document: _countDoc,
        headers: <String, String>{
          ...target.proxyHeaders.forUrl(a.graphqlEndpoint),
          if (key != null && key.isNotEmpty) 'ApiKey': key,
        },
        timeout: const Duration(seconds: 5),
      );
      if (r.statusCode != 200 || r.errorMessages.isNotEmpty) return null;
      final Object? found = r.data?['findScenes'];
      final Object? count = found is Map ? found['count'] : null;
      return count is int ? count : null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  };
});

final DocumentNode _countDoc = parseString(
  'query ChampSceneCount { findScenes(filter: {per_page: 1}) { count } }',
);

/// Proves whether [target] is the saved server [serverId] with the identity
/// ladder (D222 record, three scenes, paths as corroboration). Sends the
/// target's key, which the caller chose (the saved server's shared key, or
/// the key just entered for the server being added).
Future<AddressProof> proveAddress(
  Ref ref,
  String serverId,
  ServerIdentityTarget target,
) async {
  final IdentityCheck check = await checkSameServer(ref, serverId, target);
  switch (check.verdict) {
    case IdentityVerdict.same:
      return AddressProof(AddressStanding.same, check: check);
    case IdentityVerdict.different:
      return AddressProof(AddressStanding.different, check: check);
    case IdentityVerdict.unknown:
      int? count;
      try {
        count = await ref.read(sceneCountReaderProvider)(target);
      } catch (_) {
        count = null;
      }
      return AddressProof(
        AddressStanding.unknown,
        check: check,
        sceneCount: count,
      );
  }
}
