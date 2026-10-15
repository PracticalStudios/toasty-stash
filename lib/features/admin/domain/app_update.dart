/// Pure logic of the in-app updater (D103): version compare and picking the
/// APK that fits the phone. No I/O here.
///
/// Release asset naming (fixed; `tooling/release` produces exactly these):
/// * `ToastyStash-<version>-arm64-v8a.apk`
/// * `ToastyStash-<version>-armeabi-v7a.apk`
/// * `ToastyStash-<version>-universal.apk` (all ABIs; the fallback)
/// * no `.sha256` files: the checksums are in the release notes, and the
///   updater checks the API's own `digest` for each asset when present
/// Tags are `vX.Y.Z`, or `vX.Y.Z-beta.N` for a pre-release (what Obtainium and F-Droid tooling expect).
library;

/// ABIs the release tooling builds APKs for, plus the fallback name.
const List<String> knownAbis = <String>[
  'arm64-v8a',
  'armeabi-v7a',
  'x86_64',
  'x86',
  'armeabi',
];

/// ABIs the `-universal.apk` really contains. Keep in step with the
/// `--target-platform android-arm,android-arm64` line of
/// release-docs/.github/workflows/release.yml.
const List<String> universalAbis = <String>['arm64-v8a', 'armeabi-v7a'];

/// `major.minor.patch`, optionally with a `-pre` suffix ([isPrerelease]
/// marks it; it sorts before the same stable version, and two pre-releases
/// of one version are equal) and `+build` (dropped).
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(
    this.major,
    this.minor,
    this.patch, {
    this.isPrerelease = false,
  });

  final int major;
  final int minor;
  final int patch;
  final bool isPrerelease;

  static final RegExp _re = RegExp(
    r'^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(-[0-9A-Za-z.\-]+)?(?:\+[0-9A-Za-z.\-]+)?$',
  );

  /// Parses `1.2.3`, `v1.2.3`, `1.2`, `1.2.3+4`, `1.2.3-beta.1`; null when
  /// it is not a version.
  static AppVersion? tryParse(String? text) {
    final RegExpMatch? m = _re.firstMatch((text ?? '').trim());
    if (m == null) return null;
    return AppVersion(
      int.parse(m[1]!),
      int.tryParse(m[2] ?? '') ?? 0,
      int.tryParse(m[3] ?? '') ?? 0,
      isPrerelease: m[4] != null,
    );
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    // Same numbers: a pre-release (1.0.0-beta.1) comes before the stable
    // release (1.0.0), so a beta tester is offered the final release.
    // Two pre-releases of one version count as equal.
    if (isPrerelease == other.isPrerelease) return 0;
    return isPrerelease ? -1 : 1;
  }

  bool isNewerThan(AppVersion other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch, isPrerelease);

  /// `1.2.3`.
  @override
  String toString() => '$major.$minor.$patch';
}

/// One downloadable file of a release.
class UpdateAsset {
  const UpdateAsset({
    required this.name,
    required this.url,
    this.size,
    this.sha256,
  });

  final String name;
  final String url;

  /// Bytes, when the API said.
  final int? size;

  /// Lowercase hex SHA-256, when the API said (`digest: sha256:...`).
  final String? sha256;
}

/// The latest stable release and the APK picked for this phone.
class UpdateRelease {
  const UpdateRelease({
    required this.version,
    required this.tag,
    required this.asset,
  });

  final AppVersion version;
  final String tag;
  final UpdateAsset asset;
}

/// The asset for the first of [abis] (the phone's preference order) with a
/// matching `-<abi>.apk` name, else the `-universal.apk`, else an `.apk`
/// that names no ABI. Null when the release has no usable APK.
UpdateAsset? pickAsset(List<UpdateAsset> assets, List<String> abis) {
  final List<UpdateAsset> apks = <UpdateAsset>[
    for (final UpdateAsset a in assets)
      if (a.name.toLowerCase().endsWith('.apk')) a,
  ];
  for (final String abi in abis) {
    for (final UpdateAsset a in apks) {
      if (a.name.toLowerCase().endsWith('-${abi.toLowerCase()}.apk')) return a;
    }
  }
  // The universal APK only helps a phone that can run one of its ABIs. An
  // empty list means the phone's ABIs are unknown, so it is still offered.
  final bool universalFits =
      abis.isEmpty ||
      abis.any((String abi) => universalAbis.contains(abi.toLowerCase()));
  if (universalFits) {
    for (final UpdateAsset a in apks) {
      if (a.name.toLowerCase().endsWith('-universal.apk')) return a;
    }
  }
  for (final UpdateAsset a in apks) {
    final String n = a.name.toLowerCase();
    if (n.endsWith('-universal.apk')) continue;
    if (knownAbis.every((String abi) => !n.contains(abi))) return a;
  }
  return null;
}

final RegExp _safeFileName = RegExp(r'^[A-Za-z0-9._-]+$');

/// The asset name as a safe local file name, or null when it is not one:
/// only a plain basename of `[A-Za-z0-9._-]` is accepted, so path
/// separators and `..` (a JSON value could contain either) are rejected.
String? sanitizeUpdateFileName(String name) {
  if (name.contains('..') || !_safeFileName.hasMatch(name)) return null;
  return name;
}

/// Local file name for a downloaded asset; hostile names get a fixed name.
String updateFileName(UpdateRelease r) =>
    sanitizeUpdateFileName(r.asset.name) ?? 'update-${r.version}.apk';
