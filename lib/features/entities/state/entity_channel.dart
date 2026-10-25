/// The YouTube channel-style entity page (D52.3): which sections become
/// chips, the endless list behind each content chip, and the chip each
/// entity was left on.
///
/// Chips: Videos, Galleries, Images, Performers (studio pages only,
/// D251 Q1 A), Markers, Groups (each only when it has content), then About
/// (not on studio pages: their About is the folding block at the top,
/// D251 Q2a A). A content chip lists its related query
/// ([RelatedSpec]) page by page with Home's paging and memory window
/// (B2-4: at most [homeWindowItems] cards per list). The page keeps every
/// content chip's list while it is shown, so a chip's first page doubles
/// as the check whether the chip has content: opening a page costs one
/// list + one memoized count per content section (at most 5, 20 cards
/// each), the same order as the shelves it replaces (6 × 12).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../home/state/home_lists.dart';
import '../data/entity_detail_source.dart';
import '../domain/entity_detail.dart';
import '../domain/entity_related.dart';

/// A chip of the entity page, in bar order.
enum EntityChannelChip {
  videos,
  galleries,
  images,
  performers,
  markers,
  groups,
  about;

  String get id => name;

  static EntityChannelChip? fromId(String? id) {
    for (final EntityChannelChip c in values) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// The content chip [spec] is listed under; null: the section is a
  /// shelf in About (sub-studios, sub-tags, a tag's or group's performers,
  /// ...). A studio's performers are a chip (D251 Q1 A).
  static EntityChannelChip? of(RelatedSpec spec) => switch (spec.section) {
    RelatedSection.scenes => videos,
    RelatedSection.galleries => galleries,
    RelatedSection.images => images,
    RelatedSection.performers when spec.owner.kind == BrowseKind.studio =>
      performers,
    RelatedSection.markers => markers,
    RelatedSection.groups => groups,
    _ => null,
  };
}

/// The chip a performer page opens on when the performer is pressed from a
/// card of [kind] (OC100): a gallery card → Galleries, a scene/video card →
/// Videos, an image → Images. Null keeps the page's remembered default.
EntityChannelChip? performerChipForCard(BrowseKind? kind) => switch (kind) {
  BrowseKind.gallery => EntityChannelChip.galleries,
  BrowseKind.scene => EntityChannelChip.videos,
  BrowseKind.image => EntityChannelChip.images,
  _ => null,
};

/// [specs] split into the content chips' lists (bar order) and the
/// shelves shown in About.
({Map<EntityChannelChip, RelatedSpec> chips, List<RelatedSpec> about})
splitChannelSpecs(List<RelatedSpec> specs) {
  final Map<EntityChannelChip, RelatedSpec> found =
      <EntityChannelChip, RelatedSpec>{};
  final List<RelatedSpec> about = <RelatedSpec>[];
  for (final RelatedSpec s in specs) {
    final EntityChannelChip? c = EntityChannelChip.of(s);
    if (c == null) {
      about.add(s);
    } else {
      found.putIfAbsent(c, () => s);
    }
  }
  return (
    chips: <EntityChannelChip, RelatedSpec>{
      for (final EntityChannelChip c in EntityChannelChip.values)
        if (found[c] != null) c: found[c]!,
    },
    about: about,
  );
}

/// One content chip's endless list: [homePageSize] items per page from
/// the entity source, windowed like Home's rows.
class EntityChannelList extends HomeListNotifier {
  EntityChannelList(this.spec);

  final RelatedSpec spec;
  EntityDetailSource? _source;

  /// Scene number in the group, per scene id (a group's Videos).
  final Map<String, int> _groupIndex = <String, int>{};

  int? groupIndexOf(String id) => _groupIndex[id];

  /// Pages are read again by number when scrolled back to.
  @override
  bool get canRevive => true;

  @override
  HomeListState build() {
    _source = ref.watch(entityDetailSourceProvider);
    if (_source == null) return HomeListState(query: spec.query);
    startPaging();
    return HomeListState(query: spec.query);
  }

  @override
  Future<Result<(List<BrowseItem>, int?, bool)>> read(
    int page, {
    required bool restart,
  }) async {
    final EntityDetailSource? src = _source;
    if (src == null) {
      return const Err<(List<BrowseItem>, int?, bool)>(CancelledFailure());
    }
    final Result<RelatedPage> r = await src.related(
      spec,
      perPage: homePageSize,
      page: page + 1,
    );
    return r.map((RelatedPage p) {
      for (final RelatedItem i in p.items) {
        final int? n = i.groupIndex;
        if (n != null) _groupIndex[i.item.id] = n;
      }
      return (
        <BrowseItem>[for (final RelatedItem i in p.items) i.item],
        p.count,
        (page + 1) * homePageSize >= p.count || p.items.isEmpty,
      );
    });
  }
}

/// One list per content chip of a shown entity page; dropped with it.
final entityChannelListProvider = NotifierProvider.autoDispose
    .family<EntityChannelList, HomeListState, RelatedSpec>(
      EntityChannelList.new,
    );

/// The chip each entity page was left on in this session (kind/id →
/// chip id), so the page opens there again (D52.3). A handful of short
/// strings per visited entity.
class EntityChannelChips extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const <String, String>{};

  static String keyOf(EntityKey k) => '${k.kind.segment}/${k.id}';

  String? of(EntityKey k) => state[keyOf(k)];

  void remember(EntityKey k, EntityChannelChip chip) {
    if (state[keyOf(k)] == chip.id) return;
    state = <String, String>{...state, keyOf(k): chip.id};
  }
}

final NotifierProvider<EntityChannelChips, Map<String, String>>
entityChannelChipsProvider =
    NotifierProvider<EntityChannelChips, Map<String, String>>(
      EntityChannelChips.new,
    );
