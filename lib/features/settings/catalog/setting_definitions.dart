import 'package:flutter/widgets.dart';

import '../../../data/models/settings/server_settings.dart';

/// Settings categories (INFORMATION-ARCHITECTURE §2 Settings stack). The
/// enum name is also the `/settings/:section` route segment.
enum SettingsSectionId {
  /// Start tab, pull to refresh, haptics (D50).
  general,
  appearance,
  playback,

  /// The Feed's and Reels' own choices, the same stored values as their
  /// sheets (D50).
  feedReels,

  /// The shared ranking of Home, Reels and the Feed (O-F22; per server).
  forYou,

  /// "Data & storage": the image and video start caches.
  cache,

  /// "Privacy & security": screen protection and search history.
  privacy,
  servers,
  library,
  interface,
  security,
  metadataProviders,
  services,
  system,
  logs,
  changelog,
  about,

  /// "Support the app": the Support page, the last row of the list.
  support,
  jobs,
  statistics,

  /// Expert switch, rarely changed app options, System and DLNA (D50).
  advanced;

  static SettingsSectionId? tryParse(String? name) {
    for (final SettingsSectionId id in values) {
      if (id.name == name) return id;
    }
    return null;
  }
}

/// Heading a category is listed under (tablet mockup §12, D50).
enum SectionGroup {
  app,
  server,

  /// "Server activity".
  activity,

  /// The end of the list, without a heading: Advanced, About and Support.
  bottom,

  /// Not listed: opened from another section ([SectionDef.parent]).
  nested,
}

enum SectionKind {
  /// Preferences stored on this device; changes apply at once.
  appLocal,

  /// Server settings edited as a draft and saved with `configure*`.
  server,

  /// Opens another screen (Servers → `/servers`).
  link,

  /// Read-only server activity and app information with its own page
  /// (jobs, logs, statistics, about, changelog; P5.2/P5.3).
  admin,

  /// The Support page (nothing to set); listed only while
  /// `supportLinksConfigured`.
  support,
}

class SectionDef {
  const SectionDef(this.id, this.group, this.kind, this.icon, {this.parent});
  final SettingsSectionId id;
  final SectionGroup group;
  final SectionKind kind;
  final IconData icon;

  /// The listed section a [SectionGroup.nested] one is opened from (the
  /// row highlighted while it is open on tablets).
  final SettingsSectionId? parent;
}

enum FieldKind {
  toggle,
  integer,
  decimal,
  text,

  /// Folder on the server; offers the server folder browser.
  path,
  multiline,

  /// List of strings edited one per line.
  stringList,
  choice,
  readOnly,

  /// `general.stashes` list editor.
  libraryPaths,

  /// `interface.menuItems` visibility editor.
  menuItems,
}

/// One server setting: where it lives, how it is edited and validated.
class ServerFieldDef {
  const ServerFieldDef(
    this.id,
    this.section,
    this.group,
    this.target,
    this.path,
    this.kind, {
    this.choices = const <String>[],
    this.min,
    this.max,
    this.advanced = false,
    this.allowEmpty = true,
    this.defaultValue,
    this.pattern,
    this.itemPattern,
    this.regex = false,
    this.itemRegex = false,
    this.json = false,
    this.viewOnly = false,
  });

  final String id;
  final SettingsSectionId section;
  final String group;
  final SettingTarget target;

  /// Dot path inside [target] — same for reading and writing.
  final String path;
  final FieldKind kind;

  /// Wire values for [FieldKind.choice].
  final List<String> choices;
  final num? min;
  final num? max;

  /// Hidden unless "Show advanced settings" is on.
  final bool advanced;
  final bool allowEmpty;

  /// Value the server's web UI assumes when the key is absent (`ui` map).
  final Object? defaultValue;

  /// Whole-value format for text fields.
  final String? pattern;

  /// Per-line format for [FieldKind.stringList].
  final String? itemPattern;

  /// The text must compile as a regular expression.
  final bool regex;

  /// Every line must compile as a regular expression.
  final bool itemRegex;

  /// The text, when not empty, must be a JSON object.
  final bool json;

  /// Shown but never written by Settings (D107: library folders are changed
  /// in the Stash web interface and nowhere else).
  final bool viewOnly;

  /// Current server value, falling back to [defaultValue].
  Object? read(ServerSettings settings) =>
      settings.valueAt(target, path) ?? defaultValue;
}

enum AppFieldKind { toggle, choice, slider }

/// How app numbers are shown.
enum ValueUnit {
  count,
  speed,
  seconds,
  mb,
  percent,

  /// Resume behavior choice (0 ask, 1 always continue, 2 always start
  /// over; O-F35, D41.1).
  resumeBehavior,

  /// Start tab (0 Home, 1 Reels, 2 Feed, 3 Browse; D50.9, order D132.1).
  startTab,

  /// Caption text size in percent.
  captionSize,

  /// Caption background (0 box, 1 solid, 2 outline).
  captionBackground,

  /// Preview videos on Home (0 On, 2 Off; D54.2/D59.9).
  homePreviews,

  /// Preload next videos (0 Off, 1 Normal, 2 More; D61).
  preloadNext,

  /// Feed gallery post opening (0 Theater, 1 Gallery page, 2 Images; D74).
  feedGalleryOpen,

  /// Where the image viewer's gallery line sits (0 Bottom, 1 Top).
  galleryLine,
}

/// One app-local preference.
class AppFieldDef {
  const AppFieldDef(
    this.id,
    this.section,
    this.group,
    this.kind,
    this.defaultValue, {
    this.choices = const <num>[],
    this.min,
    this.max,
    this.step,
    this.unit = ValueUnit.count,
    this.advanced = false,
    this.panel,
  });

  final String id;

  /// Null for preferences shown outside a category.
  final SettingsSectionId? section;
  final String? group;
  final AppFieldKind kind;
  final Object defaultValue;
  final List<num> choices;
  final num? min;
  final num? max;
  final num? step;
  final ValueUnit unit;
  final bool advanced;

  /// Id of the one row that edits this value together with others
  /// (caption size and background: "Caption style"); null = its own row.
  final String? panel;
}
