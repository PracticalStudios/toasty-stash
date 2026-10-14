/// For you feedback from a card's "⋮" menu (D76.4, D77): More like this
/// (toast + Undo), Less like this (the card folds in place into "You'll
/// see less like this · Undo", like YouTube's "Not interested") and Never
/// show… (a second small window with the card's performers, studio and
/// tags as checkboxes; the card folds). While learning is paused the
/// choice is still saved and the toast says so, with Resume.
///
/// Folds are per app run, keyed by the card's item key (`scene-12`), so
/// every list that shows that card (Home, Browse, the Feed) folds it.
library;

export '../state/foryou_folds.dart';
export 'foryou_fold_surface.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_item.dart';
import '../../browse/model/browse_kind.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_feedback.dart';
import '../state/foryou_folds.dart';
import '../state/foryou_settings.dart';

/// The three menu actions.
abstract final class ForYouCardFeedback {
  /// More like this: the profile moves like a full like; a toast offers
  /// Undo (or, while paused, Resume).
  static void more(BuildContext context, ProviderContainer ref, FeedPost post) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouFeedbackController ctl = ref.read(
      forYouFeedbackProvider.notifier,
    );
    final ForYouFeedbackToken token = ctl.feedback(
      post,
      ForYouFeedbackKind.more,
    );
    if (ref.read(forYouPausedProvider)) {
      showStashToast(
        context,
        message: l.forYouSavedPaused,
        actionLabel: l.forYouResume,
        onAction: () => ref.read(forYouPausedProvider.notifier).resume(),
      );
      return;
    }
    showStashToast(
      context,
      message: l.forYouMoreDone,
      actionLabel: l.feedUndo,
      onAction: () => ctl.undo(token),
    );
  }

  /// Less like this: a strong meh, the card hidden and folded in place.
  static void less(BuildContext context, ProviderContainer ref, FeedPost post) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouFolds folds = ref.read(forYouFoldsProvider.notifier);
    final ForYouFeedbackController ctl = ref.read(
      forYouFeedbackProvider.notifier,
    );
    late final ForYouFeedbackToken token;
    // Folded before the edit lands, so a list that drops hidden cards
    // keeps this one in place.
    folds.fold(
      post.key,
      ForYouFold(
        text: ref.read(forYouPausedProvider)
            ? l.forYouSavedPaused
            : l.forYouLessDone,
        undo: () {
          ctl.undo(token);
          folds.unfold(post.key);
        },
      ),
    );
    token = ctl.feedback(post, ForYouFeedbackKind.less);
  }

  /// The card's performers, studio and tags as Never show choices.
  static List<(NeverShowKind, NamedRef)> choicesOf(FeedPost post) =>
      <(NeverShowKind, NamedRef)>[
        for (final NamedRef p in post.performers) (NeverShowKind.performer, p),
        if (post.studio case final NamedRef s) (NeverShowKind.studio, s),
        for (final NamedRef t in post.tags) (NeverShowKind.tag, t),
      ];

  /// Never show…: pick from the card's own performers, studio and tags;
  /// the picked ones join Never show and the card folds.
  static Future<void> neverShow(
    BuildContext context,
    ProviderContainer ref,
    FeedPost post,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<(NeverShowKind, NamedRef)> choices = choicesOf(post);
    if (choices.isEmpty) return;
    final List<(NeverShowKind, NamedRef)>? picked =
        await showStashWindow<List<(NeverShowKind, NamedRef)>>(
          context,
          kind: StashWindowKind.menu,
          label: l.forYouNeverWindowTitle,
          builder: (BuildContext c) => _NeverShowWindow(choices: choices),
        );
    if (picked == null || picked.isEmpty || !context.mounted) return;
    final ForYouFolds folds = ref.read(forYouFoldsProvider.notifier);
    final ForYouFeedbackController ctl = ref.read(
      forYouFeedbackProvider.notifier,
    );
    final String first = picked.first.$2.name;
    // dd-r2 F15: the other cards of the picked performers, studio and tags
    // on this screen fold too, with the same Undo.
    final List<String> keys = <String>[
      post.key,
      for (final (NeverShowKind k, NamedRef r) in picked)
        forYouNeverFoldKey(k, r.id),
    ];
    folds.foldAll(
      keys,
      ForYouFold(
        text: picked.length == 1
            ? l.forYouNeverShowing(first)
            : l.forYouNeverShowingMore(first, picked.length - 1),
        undo: () {
          ctl.showAgain(<(NeverShowKind, String)>[
            for (final (NeverShowKind k, NamedRef r) in picked) (k, r.id),
          ]);
          folds.unfoldAll(keys);
        },
      ),
    );
    ctl.neverShow(picked);
  }
}

class _NeverShowWindow extends StatefulWidget {
  const _NeverShowWindow({required this.choices});

  final List<(NeverShowKind, NamedRef)> choices;

  @override
  State<_NeverShowWindow> createState() => _NeverShowWindowState();
}

class _NeverShowWindowState extends State<_NeverShowWindow> {
  final Set<int> _on = <int>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    String kind(NeverShowKind k) => switch (k) {
      NeverShowKind.performer => l.forYouNeverKindPerformer,
      NeverShowKind.studio => l.forYouNeverKindStudio,
      NeverShowKind.tag => l.forYouNeverKindTag,
    };
    return StashWindowFrame(
      title: l.forYouNeverWindowTitle,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < widget.choices.length; i++)
            AnchoredWindowRow(
              key: ValueKey<String>('foryou-never-pick-$i'),
              toggled: _on.contains(i),
              semanticLabel:
                  '${widget.choices[i].$2.name}, ${kind(widget.choices[i].$1)}',
              onTap: () =>
                  setState(() => _on.contains(i) ? _on.remove(i) : _on.add(i)),
              child: Row(
                children: <Widget>[
                  IgnorePointer(
                    child: Checkbox(value: _on.contains(i), onChanged: (_) {}),
                  ),
                  Expanded(
                    child: Text(
                      widget.choices[i].$2.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    kind(widget.choices[i].$1),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: StashTokens.space2,
        runSpacing: StashTokens.space2,
        children: <Widget>[
          StashButton(
            key: const ValueKey<String>('foryou-never-cancel'),
            label: l.commonCancel,
            variant: StashButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
          StashButton(
            key: const ValueKey<String>('foryou-never-confirm'),
            label: l.forYouNeverConfirm,
            onPressed: _on.isEmpty
                ? null
                : () => Navigator.of(context).pop(<(NeverShowKind, NamedRef)>[
                    for (final int i in (_on.toList()..sort()))
                      widget.choices[i],
                  ]),
          ),
        ],
      ),
    );
  }
}

/// The For you item key of a scene or gallery card (`scene-12`), the key
/// its fold is kept under; null for other kinds (no For you rows).
String? forYouFoldKeyOf(String kindSegment, String id) => switch (kindSegment) {
  'scene' || 'scenes' => 'scene-$id',
  'gallery' || 'galleries' => 'gallery-$id',
  _ => null,
};

/// Fold key of a performer, studio or tag just put on Never show: every
/// card of it on screen folds (dd-r2 F15).
String forYouNeverFoldKey(NeverShowKind kind, String id) =>
    'never-${kind.name}-$id';

/// The [forYouNeverFoldKey]s a scene or gallery card folds under: its
/// performers, studio and tags; none for other kinds.
List<String> forYouNeverFoldKeysOf(BrowseItem item) {
  if (item.kind != BrowseKind.scene && item.kind != BrowseKind.gallery) {
    return const <String>[];
  }
  final String? studio = item.studioId;
  return <String>[
    for (final p in item.performers)
      forYouNeverFoldKey(NeverShowKind.performer, p.id),
    if (studio != null) forYouNeverFoldKey(NeverShowKind.studio, studio),
    for (final t in item.tags) forYouNeverFoldKey(NeverShowKind.tag, t.id),
  ];
}

/// The [forYouNeverFoldKey]s a Feed post folds under: its performers,
/// studio and tags (dd-r3 N8: the Feed is a For you surface, so Never show
/// folds that entity's other posts on screen too).
List<String> forYouNeverFoldKeysOfPost(FeedPost post) => <String>[
  for (final NamedRef p in post.performers)
    forYouNeverFoldKey(NeverShowKind.performer, p.id),
  if (post.studio case final NamedRef s)
    forYouNeverFoldKey(NeverShowKind.studio, s.id),
  for (final NamedRef t in post.tags)
    forYouNeverFoldKey(NeverShowKind.tag, t.id),
];

/// The fold a card shows: its own ([itemKey]) or, when one of its
/// performers, studio or tags was just put on Never show, that one's.
ForYouFold? forYouFoldOf(
  Map<String, ForYouFold> folds,
  String? itemKey,
  List<String> neverKeys,
) {
  if (itemKey == null) return null;
  final ForYouFold? own = folds[itemKey];
  if (own != null) return own;
  for (final String k in neverKeys) {
    final ForYouFold? f = folds[k];
    if (f != null) return f;
  }
  return null;
}

/// The two folds a card can show: its own (the card acted on) and, when
/// one of its performers, studio or tags was just put on Never show, that
/// entity's. D85.6 (N11): only the acted card shows a message; a card
/// that matches a Never show entity alone collapses to nothing.
(ForYouFold?, ForYouFold?) forYouFoldsFor(
  Map<String, ForYouFold> folds,
  String itemKey,
  List<String> neverKeys,
) {
  final ForYouFold? own = folds[itemKey];
  if (own != null) return (own, null);
  for (final String k in neverKeys) {
    final ForYouFold? f = folds[k];
    if (f != null) return (null, f);
  }
  return (null, null);
}

/// [child], or its fold ("You'll see less like this · Undo") while the
/// card with [itemKey] is folded. D85.6: a card of an entity just put on
/// Never show (not the acted card) collapses to nothing, animated. In a
/// fixed slot (a grid cell) the fold fills the slot; in a list it is one
/// short row.
class ForYouFoldable extends ConsumerWidget {
  const ForYouFoldable({
    super.key,
    required this.itemKey,
    required this.child,
    this.neverKeys = const <String>[],
  });

  /// Null: never folds (the child as is).
  final String? itemKey;
  final Widget child;

  /// [forYouNeverFoldKeysOf] the card.
  final List<String> neverKeys;

  /// Key of the fold of [itemKey].
  static Key foldKey(String itemKey) =>
      ValueKey<String>('foryou-fold-$itemKey');

  /// Key of the collapsing slot of a never-shown card [itemKey] (D85.6:
  /// the other matching cards vanish, only the acted card keeps the
  /// message and Undo).
  static Key collapseKey(String itemKey) =>
      ValueKey<String>('foryou-collapse-$itemKey');

  /// Least height of the fold as a list row.
  static const double compactHeight = 56;

  /// How long a Never show card collapses to nothing (D85.6).
  static const Duration collapseDuration = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? itemKey = this.itemKey;
    if (itemKey == null) return child;
    final (ForYouFold?, ForYouFold?) folds = ref.watch(
      forYouFoldsProvider.select(
        (Map<String, ForYouFold> m) => forYouFoldsFor(m, itemKey, neverKeys),
      ),
    );
    final ForYouFold? own = folds.$1;
    if (own != null) {
      final AppLocalizations l = AppLocalizations.of(context);
      final StashPalette p = StashPalette.of(context);
      return Container(
        key: foldKey(itemKey),
        alignment: Alignment.center,
        // In a list the fold is one compact row (dd-r1 F15, like YouTube's
        // "Video removed · Undo"); in a fixed slot it fills the slot.
        constraints: const BoxConstraints(minHeight: compactHeight),
        padding: const EdgeInsetsDirectional.fromSTEB(
          StashTokens.space4,
          StashTokens.space2,
          StashTokens.space2,
          StashTokens.space2,
        ),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(StashTokens.radiusThumb),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                own.text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: p.textMuted),
              ),
            ),
            TextButton(
              key: ValueKey<String>('foryou-fold-undo-$itemKey'),
              onPressed: own.undo,
              child: Text(l.feedUndo),
            ),
          ],
        ),
      );
    }
    if (folds.$2 != null) {
      return _CollapsingCard(key: collapseKey(itemKey), child: child);
    }
    return child;
  }
}

/// A never-shown card on its way out (D85.6): the card animates from its
/// full size to nothing (only the acted card keeps the message and Undo).
class _CollapsingCard extends StatefulWidget {
  const _CollapsingCard({super.key, required this.child});

  final Widget child;

  @override
  State<_CollapsingCard> createState() => _CollapsingCardState();
}

class _CollapsingCardState extends State<_CollapsingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _c.duration = StashMotion.of(
      context,
      ForYouFoldable.collapseDuration,
    );
    _c.animateTo(0, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: SizeTransition(
        alignment: AlignmentDirectional.topStart,
        sizeFactor: _c,
        child: FadeTransition(opacity: _c, child: widget.child),
      ),
    ),
  );
}
