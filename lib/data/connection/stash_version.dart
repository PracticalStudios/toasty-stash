/// A Stash release number (`v0.30.1`), compared numerically (D31).
///
/// Parses the `version.version` string a server reports: an optional `v`,
/// then `major.minor.patch`, then anything else (`-12-gabc123` on builds
/// between releases), which is ignored.
class StashVersion implements Comparable<StashVersion> {
  const StashVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  static final RegExp _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)');

  /// Null for null, empty, or unreadable input (e.g. a dev build).
  static StashVersion? tryParse(String? raw) {
    if (raw == null) return null;
    final RegExpMatch? m = _pattern.firstMatch(raw.trim());
    if (m == null) return null;
    return StashVersion(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  @override
  int compareTo(StashVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(StashVersion other) => compareTo(other) < 0;
  bool operator >(StashVersion other) => compareTo(other) > 0;
  bool operator >=(StashVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is StashVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => 'v$major.$minor.$patch';
}
