/// Scraped results as editor values (P3.4, D7 / D8 / D15): a scraper's or
/// stash-box's answer (plain JSON as the server sent it) turned into the
/// stored form the editors use (`edit_forms.dart`), the field-by-field
/// comparison with the current draft, and the values a user picked.
///
/// Nothing here writes: picked values go into the editor's draft and are
/// only sent when the user saves. Linked items (studio, performers, tags,
/// groups) are taken only when the server matched them to an item in the
/// library (`stored_id`); the others are listed as "not in your library".
/// Images stay URLs (or data URLs): the server downloads a remote image
/// itself when the draft is saved, so the app never fetches it.
///
/// Costs: one result of F fields with at most R rows per list maps and
/// compares in O(F·R) time and memory.
library;

import '../../../data/repos/entities/entity_repositories.dart' show EditEntity;
import 'edit_fields.dart';
import 'edit_forms.dart';

/// Kinds the server can scrape (studios, tags and markers have no
/// single-item scrape into an editor).
bool scrapableKind(EditEntity kind) =>
    kind == EditEntity.scene ||
    kind == EditEntity.performer ||
    kind == EditEntity.gallery ||
    kind == EditEntity.image ||
    kind == EditEntity.group;

/// The kind of library item a linked field of a scrape holds (the fields
/// whose unmatched names can be created from the scrape page); null for
/// other fields.
EditEntity? scrapeLinkKind(String key) => switch (key) {
  'studio_id' => EditEntity.studio,
  'performer_ids' => EditEntity.performer,
  'tag_ids' => EditEntity.tag,
  'groups' => EditEntity.group,
  _ => null,
};

/// [v] with the unmatched [name] of linked field [key] matched to the new
/// library item [id] (created from the scrape page): the item joins the
/// field's scraped value (a studio replaces it) and the name leaves
/// [ScrapedValues.missing]. O(rows of that field).
ScrapedValues withCreatedLink(
  ScrapedValues v,
  String key,
  String name,
  String id,
) {
  final Map<String, Object?> link = <String, Object?>{
    'id': id,
    'name': name,
    if (key == 'groups') 'scene_index': null,
  };
  final Map<String, Object?> values = <String, Object?>{...v.values};
  if (key == 'studio_id') {
    values[key] = link;
  } else {
    final Object? rows = values[key];
    values[key] = <Object?>[if (rows is List) ...rows, link];
  }
  final Map<String, List<String>> missing = <String, List<String>>{};
  for (final MapEntry<String, List<String>> e in v.missing.entries) {
    final List<String> left = e.key == key
        ? <String>[
            for (final String n in e.value)
              if (n != name) n,
          ]
        : e.value;
    if (left.isNotEmpty) missing[e.key] = left;
  }
  return ScrapedValues(
    kind: v.kind,
    values: values,
    images: v.images,
    missing: missing,
    label: v.label,
    subtitle: v.subtitle,
    thumbnail: v.thumbnail,
    stashBoxEndpoint: v.stashBoxEndpoint,
  );
}

/// Kinds a stash-box can be queried for (the tagger, D8 / D15).
bool stashBoxKind(EditEntity kind) =>
    kind == EditEntity.scene || kind == EditEntity.performer;

/// Image slots (update input names) a scrape of [kind] can fill.
List<String> scrapeImageSlots(EditEntity kind) => switch (kind) {
  EditEntity.scene => const <String>['cover_image'],
  EditEntity.performer => const <String>['image'],
  EditEntity.group => const <String>['front_image', 'back_image'],
  _ => const <String>[],
};

/// Draft key holding scraped images waiting for the next save
/// (`{slot: url}`). Not a field: it is sent next to the changed fields.
const String kPendingImagesKey = '_scraped_images';

/// One scraped item as editor values.
class ScrapedValues {
  const ScrapedValues({
    required this.kind,
    required this.values,
    this.images = const <String, String>{},
    this.missing = const <String, List<String>>{},
    this.label = '',
    this.subtitle,
    this.thumbnail,
    this.stashBoxEndpoint,
  });

  final EditEntity kind;

  /// Stored-form values keyed by update input field name; only fields the
  /// result has a value for.
  final Map<String, Object?> values;

  /// Image slot → URL or data URL.
  final Map<String, String> images;

  /// Field key → names the server could not match to a library item.
  final Map<String, List<String>> missing;

  /// Title or name for the result list.
  final String label;

  /// Date, studio or disambiguation for the result list.
  final String? subtitle;

  /// First image, for the result list (URL or data URL).
  final String? thumbnail;

  /// The stash-box the result came from (tagger), else null.
  final String? stashBoxEndpoint;

  bool get isEmpty => values.isEmpty && images.isEmpty;
}

// ------------------------------------------------------------ raw → stored

String? _s(Object? v) {
  if (v == null) return null;
  final String t = '$v'.trim();
  return t.isEmpty ? null : t;
}

List<String> _strings(Object? v) => <String>[
  if (v is List)
    for (final Object? x in v)
      if (_s(x) != null) _s(x)!,
];

List<Map<String, Object?>> _objects(Object? v) => <Map<String, Object?>>[
  if (v is List)
    for (final Object? x in v)
      if (x is Map) x.cast<String, Object?>(),
];

/// `YYYY`, `YYYY-MM` or `YYYY-MM-DD` from a scraped date (a time part is
/// dropped); null when it is not a date.
String? scrapedDate(Object? raw) {
  final String? s = _s(raw);
  if (s == null) return null;
  final RegExpMatch? m = RegExp(r'^(\d{4}(?:-\d{2}(?:-\d{2})?)?)')
      .firstMatch(s);
  final String? d = m?.group(1);
  return d != null && isValidEditDate(d) ? d : null;
}

/// A scraped gender ("Female", "Transgender Male", "non-binary") as the
/// server's enum name; null when unknown.
String? scrapedGender(Object? raw) {
  final String? s = _s(raw);
  if (s == null) return null;
  final String wire = s.toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
  const Map<String, String> aliases = <String, String>{
    'TRANS_FEMALE': 'TRANSGENDER_FEMALE',
    'TRANS_MALE': 'TRANSGENDER_MALE',
    'NONBINARY': 'NON_BINARY',
  };
  final String v = aliases[wire] ?? wire;
  return editGenders.contains(v) ? v : null;
}

/// A scraped circumcision value as the enum name; null when unknown.
String? scrapedCircumcised(Object? raw) {
  final String? s = _s(raw)?.toUpperCase();
  return s != null && editCircumcised.contains(s) ? s : null;
}

/// The first whole number in [raw] ("170 cm" → 170); null when none.
int? scrapedWhole(Object? raw) {
  if (raw is int) return raw;
  final String? s = _s(raw);
  if (s == null) return null;
  final RegExpMatch? m = RegExp(r'\d+').firstMatch(s);
  return m == null ? null : int.tryParse(m.group(0)!);
}

/// The first number in [raw] ("15.5 cm" → 15.5); null when none.
double? scrapedDecimal(Object? raw) {
  if (raw is num) return raw.toDouble();
  final String? s = _s(raw);
  if (s == null) return null;
  final RegExpMatch? m = RegExp(r'\d+(?:\.\d+)?').firstMatch(s);
  return m == null ? null : double.tryParse(m.group(0)!);
}

/// A scraped length (`h:mm:ss`, `m:ss` or seconds) in seconds.
int? scrapedDuration(Object? raw) {
  if (raw is int) return raw;
  final String? s = _s(raw);
  return s == null ? null : parseEditDuration(s);
}

/// Career start and end from the older free-text `career_length`
/// ("2010 - 2015", "2010-", "2010 - present").
(String?, String?) scrapedCareer(Object? raw) {
  final String? s = _s(raw);
  if (s == null) return (null, null);
  final List<String> years = <String>[
    for (final RegExpMatch m in RegExp(r'\b\d{4}\b').allMatches(s)) m.group(0)!,
  ];
  if (years.isEmpty) return (null, null);
  return (years.first, years.length > 1 ? years[1] : null);
}

/// Comma-separated aliases as a list.
List<String> scrapedAliases(Object? raw) => <String>[
  for (final String a in (_s(raw) ?? '').split(','))
    if (a.trim().isNotEmpty) a.trim(),
];

/// Linked items the server matched, plus the names it could not match.
(List<Map<String, Object?>>, List<String>) _links(Object? raw) {
  final List<Map<String, Object?>> found = <Map<String, Object?>>[];
  final List<String> missing = <String>[];
  final Set<String> seen = <String>{};
  for (final Map<String, Object?> r in _objects(raw)) {
    final String? id = _s(r['stored_id']);
    final String name = _s(r['name']) ?? '';
    if (id != null) {
      if (seen.add(id)) {
        found.add(<String, Object?>{'id': id, 'name': name});
      }
    } else if (name.isNotEmpty) {
      missing.add(name);
    }
  }
  return (found, missing);
}

/// [raw] (one scraped item of [kind], as the server's JSON) as editor
/// values. [stashBoxEndpoint] is set for a stash-box result: its
/// `remote_site_id` then becomes a stash ID of that endpoint.
ScrapedValues scrapedValuesOf(
  EditEntity kind,
  Map<String, Object?> raw, {
  String? stashBoxEndpoint,
}) {
  final Map<String, Object?> v = <String, Object?>{};
  final Map<String, String> images = <String, String>{};
  final Map<String, List<String>> missing = <String, List<String>>{};

  void text(String key, [String? from]) {
    final String? s = _s(raw[from ?? key]);
    if (s != null) v[key] = s;
  }

  void date(String key, [String? from]) {
    final String? d = scrapedDate(raw[from ?? key]);
    if (d != null) v[key] = d;
  }

  void urls() {
    final List<String> u = _strings(raw['urls']);
    if (u.isNotEmpty) v['urls'] = u;
  }

  void studio() {
    final Object? s = raw['studio'];
    if (s is! Map) return;
    final (List<Map<String, Object?>> found, List<String> miss) = _links(
      <Object?>[s],
    );
    if (found.isNotEmpty) v['studio_id'] = found.first;
    if (miss.isNotEmpty) missing['studio_id'] = miss;
  }

  void many(String key, String from) {
    final (List<Map<String, Object?>> found, List<String> miss) = _links(
      raw[from],
    );
    if (found.isNotEmpty) v[key] = found;
    if (miss.isNotEmpty) missing[key] = miss;
  }

  void stashId() {
    final String? remote = _s(raw['remote_site_id']);
    final String? endpoint = _s(stashBoxEndpoint);
    if (remote == null || endpoint == null) return;
    v['stash_ids'] = <Map<String, Object?>>[
      <String, Object?>{'endpoint': endpoint, 'stash_id': remote},
    ];
  }

  void image(String slot, Object? url) {
    final String? u = _s(url);
    if (u != null) images[slot] = u;
  }

  String label = '';
  String? subtitle;
  switch (kind) {
    case EditEntity.scene:
      text('title');
      text('code');
      date('date');
      text('director');
      studio();
      many('performer_ids', 'performers');
      many('tag_ids', 'tags');
      final (List<Map<String, Object?>> groups, List<String> missGroups) =
          _links(raw['groups']);
      if (groups.isNotEmpty) {
        v['groups'] = <Map<String, Object?>>[
          for (final Map<String, Object?> g in groups)
            <String, Object?>{...g, 'scene_index': null},
        ];
      }
      if (missGroups.isNotEmpty) missing['groups'] = missGroups;
      urls();
      stashId();
      text('details');
      image('cover_image', raw['image']);
      label = _s(raw['title']) ?? _s(raw['code']) ?? '';
    case EditEntity.performer:
      text('name');
      text('disambiguation');
      final List<String> aliases = scrapedAliases(raw['aliases']);
      if (aliases.isNotEmpty) v['alias_list'] = aliases;
      final String? gender = scrapedGender(raw['gender']);
      if (gender != null) v['gender'] = gender;
      date('birthdate');
      date('death_date');
      text('country');
      text('ethnicity');
      text('hair_color');
      text('eye_color');
      final int? height = scrapedWhole(raw['height']);
      if (height != null && height > 0) v['height_cm'] = height;
      final int? weight = scrapedWhole(raw['weight']);
      if (weight != null && weight > 0) v['weight'] = weight;
      text('measurements');
      text('fake_tits');
      final double? penis = scrapedDecimal(raw['penis_length']);
      if (penis != null && penis > 0) v['penis_length'] = penis;
      final String? circ = scrapedCircumcised(raw['circumcised']);
      if (circ != null) v['circumcised'] = circ;
      text('tattoos');
      text('piercings');
      final String? start = scrapedDate(raw['career_start']);
      final String? end = scrapedDate(raw['career_end']);
      if (start != null || end != null) {
        if (start != null) v['career_start'] = start;
        if (end != null) v['career_end'] = end;
      } else {
        final (String? s, String? e) = scrapedCareer(raw['career_length']);
        if (s != null) v['career_start'] = s;
        if (e != null) v['career_end'] = e;
      }
      many('tag_ids', 'tags');
      urls();
      stashId();
      text('details');
      final List<String> pics = _strings(raw['images']);
      image('image', pics.isNotEmpty ? pics.first : raw['image']);
      label = _s(raw['name']) ?? '';
      subtitle = _s(raw['disambiguation']);
    case EditEntity.gallery:
    case EditEntity.image:
      text('title');
      text('code');
      date('date');
      text('photographer');
      studio();
      many('performer_ids', 'performers');
      many('tag_ids', 'tags');
      urls();
      text('details');
      label = _s(raw['title']) ?? _s(raw['code']) ?? '';
    case EditEntity.group:
      text('name');
      text('aliases');
      final int? duration = scrapedDuration(raw['duration']);
      if (duration != null && duration > 0) v['duration'] = duration;
      date('date');
      text('director');
      studio();
      many('tag_ids', 'tags');
      urls();
      text('synopsis');
      image('front_image', raw['front_image']);
      image('back_image', raw['back_image']);
      label = _s(raw['name']) ?? '';
    case EditEntity.studio:
    case EditEntity.tag:
    case EditEntity.marker:
      break;
  }
  if (subtitle == null) {
    final Object? st = raw['studio'];
    subtitle = <String>[
      ?v['date'] as String?,
      if (st is Map && _s(st['name']) != null) _s(st['name'])!,
    ].join(' · ');
    if (subtitle.isEmpty) subtitle = null;
  }
  return ScrapedValues(
    kind: kind,
    values: v,
    images: images,
    missing: missing,
    label: label,
    subtitle: subtitle,
    thumbnail: images.values.isEmpty ? null : images.values.first,
    stashBoxEndpoint: stashBoxEndpoint,
  );
}

// ------------------------------------------------------------ compare

/// One line of the scrape comparison: what the draft holds now and what
/// the scrape offers (for lists, the draft's rows plus the new ones).
class ScrapeCompareRow {
  const ScrapeCompareRow({
    required this.key,
    this.spec,
    required this.current,
    required this.scraped,
    this.imageSlot = false,
  });

  /// Field key or image slot.
  final String key;

  /// The field (null for an image slot).
  final EditFieldSpec? spec;

  /// Stored-form value of the draft now (image rows: the pending image).
  final Object? current;

  /// Stored-form value the scrape would set.
  final Object? scraped;

  final bool imageSlot;

  /// The draft has no value for this field yet.
  bool get currentEmpty {
    final Object? c = current;
    return c == null ||
        c == '' ||
        (c is List && c.isEmpty) ||
        (c is Map && c.isEmpty && spec?.type != EditFieldType.linkOne);
  }
}

bool _sameRow(Object? a, Object? b, String idKey) =>
    a is Map && b is Map && '${a[idKey]}' == '${b[idKey]}';

/// [current] rows with the rows of [add] not already there (by [idKey];
/// strings compared ignoring case).
List<Object?> _union(Object? current, Object? add, {String idKey = 'id'}) {
  final List<Object?> out = <Object?>[if (current is List) ...current];
  if (add is! List) return out;
  for (final Object? x in add) {
    final bool present = out.any(
      (Object? y) => x is String && y is String
          ? x.toLowerCase() == y.toLowerCase()
          : _sameRow(x, y, idKey),
    );
    if (!present) out.add(editCopy(x));
  }
  return out;
}

/// Stash IDs: a scraped ID replaces the draft's ID of the same endpoint.
List<Object?> _mergeStashIds(Object? current, Object? add) {
  final List<Object?> out = <Object?>[if (current is List) ...current];
  if (add is! List) return out;
  for (final Object? x in add) {
    if (x is! Map) continue;
    final int i = out.indexWhere(
      (Object? y) => y is Map && '${y['endpoint']}' == '${x['endpoint']}',
    );
    if (i >= 0) {
      out[i] = editCopy(x);
    } else {
      out.add(editCopy(x));
    }
  }
  return out;
}

/// The rows where [scraped] would change the draft, in the editor's field
/// order, then the image slots. [fields] are the editor's fields (so a
/// field the server lacks, D31, is never offered); [current] is the draft
/// in stored form (`storedOfDraft`); [pendingImages] the draft's images;
/// [imageSlots] the slots the server accepts.
List<ScrapeCompareRow> scrapeCompareRows(
  List<EditFieldSpec> fields,
  Map<String, Object?> current,
  ScrapedValues scraped, {
  Map<String, String> pendingImages = const <String, String>{},
  List<String>? imageSlots,
}) {
  final List<ScrapeCompareRow> rows = <ScrapeCompareRow>[];
  for (final EditFieldSpec f in fields) {
    if (!scraped.values.containsKey(f.key)) continue;
    final Object? now = current[f.key];
    final Object? offered = scraped.values[f.key];
    final Object? next = switch (f.type) {
      EditFieldType.linkMany ||
      EditFieldType.sceneGroups => _union(now, offered),
      EditFieldType.textList => _union(now, offered, idKey: ''),
      EditFieldType.stashIds => _mergeStashIds(now, offered),
      _ => offered,
    };
    final Object? normalized = normalizeStored(f, next);
    if (editValuesEqual(normalizeStored(f, now), normalized)) continue;
    rows.add(
      ScrapeCompareRow(key: f.key, spec: f, current: now, scraped: normalized),
    );
  }
  final List<String> slots = imageSlots ?? scrapeImageSlots(scraped.kind);
  for (final String slot in slots) {
    final String? url = scraped.images[slot];
    if (url == null || pendingImages[slot] == url) continue;
    rows.add(
      ScrapeCompareRow(
        key: slot,
        current: pendingImages[slot],
        scraped: url,
        imageSlot: true,
      ),
    );
  }
  return rows;
}

/// Rows picked by default: every row whose scraped value would fill an
/// empty field or adds rows to a list; other changed values too, since
/// the user asked for this result (the web UI's default).
Set<String> defaultScrapePicks(List<ScrapeCompareRow> rows) => <String>{
  for (final ScrapeCompareRow r in rows) r.key,
};

/// What applying [picked] rows puts into the draft.
class ScrapeApplication {
  const ScrapeApplication({
    this.values = const <String, Object?>{},
    this.images = const <String, String>{},
  });

  /// Stored-form values keyed by field.
  final Map<String, Object?> values;

  /// Image slot → URL.
  final Map<String, String> images;

  bool get isEmpty => values.isEmpty && images.isEmpty;
  int get count => values.length + images.length;
}

ScrapeApplication applyScrapePicks(
  List<ScrapeCompareRow> rows,
  Set<String> picked,
) {
  final Map<String, Object?> values = <String, Object?>{};
  final Map<String, String> images = <String, String>{};
  for (final ScrapeCompareRow r in rows) {
    if (!picked.contains(r.key)) continue;
    if (r.imageSlot) {
      images[r.key] = '${r.scraped}';
    } else {
      values[r.key] = editCopy(r.scraped);
    }
  }
  return ScrapeApplication(values: values, images: images);
}

/// The draft's pending scraped images (`{slot: url}`).
Map<String, String> pendingImagesOf(Map<String, Object?> draft) {
  final Object? v = draft[kPendingImagesKey];
  if (v is! Map) return const <String, String>{};
  return <String, String>{
    for (final MapEntry<Object?, Object?> e in v.entries)
      if (e.value is String && (e.value as String).isNotEmpty)
        '${e.key}': e.value as String,
  };
}

/// A draft's text for a fragment scrape ([kind]'s `Scraped*Input`): the
/// fields a scraper can match on, from the draft in stored form.
Map<String, Object?> scrapeFragmentOf(
  EditEntity kind,
  Map<String, Object?> stored,
) {
  String? s(String k) => _s(stored[k]);
  final List<String> urls = _strings(stored['urls']);
  return switch (kind) {
    EditEntity.scene => <String, Object?>{
      'title': ?s('title'),
      'code': ?s('code'),
      'details': ?s('details'),
      'director': ?s('director'),
      'date': ?s('date'),
      if (urls.isNotEmpty) 'urls': urls,
    },
    EditEntity.performer => <String, Object?>{
      'name': ?s('name'),
      'disambiguation': ?s('disambiguation'),
      if (urls.isNotEmpty) 'urls': urls,
    },
    EditEntity.gallery => <String, Object?>{
      'title': ?s('title'),
      'code': ?s('code'),
      'details': ?s('details'),
      'photographer': ?s('photographer'),
      'date': ?s('date'),
      if (urls.isNotEmpty) 'urls': urls,
    },
    EditEntity.image => <String, Object?>{
      'title': ?s('title'),
      'code': ?s('code'),
      'details': ?s('details'),
      'date': ?s('date'),
      if (urls.isNotEmpty) 'urls': urls,
    },
    _ => const <String, Object?>{},
  };
}

/// A candidate from a name search as a fragment for the follow-up scrape
/// that fetches the full record (Stash web UI `scrapeFromQuery`).
Map<String, Object?> scrapeFragmentOfResult(
  EditEntity kind,
  Map<String, Object?> raw,
) {
  String? s(String k) => _s(raw[k]);
  final List<String> urls = _strings(raw['urls']);
  return switch (kind) {
    EditEntity.scene => <String, Object?>{
      'title': ?s('title'),
      'code': ?s('code'),
      'details': ?s('details'),
      'director': ?s('director'),
      'date': ?s('date'),
      'remote_site_id': ?s('remote_site_id'),
      if (urls.isNotEmpty) 'urls': urls,
    },
    EditEntity.performer => <String, Object?>{
      for (final String k in const <String>[
        'name',
        'disambiguation',
        'gender',
        'birthdate',
        'death_date',
        'ethnicity',
        'country',
        'eye_color',
        'hair_color',
        'height',
        'weight',
        'measurements',
        'fake_tits',
        'penis_length',
        'circumcised',
        'career_length',
        'career_start',
        'career_end',
        'tattoos',
        'piercings',
        'aliases',
        'details',
        'remote_site_id',
      ])
        k: ?s(k),
      if (urls.isNotEmpty) 'urls': urls,
    },
    _ => const <String, Object?>{},
  };
}
