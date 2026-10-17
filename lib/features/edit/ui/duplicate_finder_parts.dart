part of 'duplicate_finder_screen.dart';

String _accuracyLabel(AppLocalizations l, DuplicateAccuracy a) => switch (a) {
  DuplicateAccuracy.exact => l.dupesAccuracyExact,
  DuplicateAccuracy.high => l.dupesAccuracyHigh,
  DuplicateAccuracy.medium => l.dupesAccuracyMedium,
  DuplicateAccuracy.low => l.dupesAccuracyLow,
};

String _durationLabel(AppLocalizations l, DuplicateDuration d) => switch (d) {
  DuplicateDuration.any => l.dupesDurationAny,
  DuplicateDuration.equal => l.dupesDurationEqual,
  _ => l.dupesDurationSeconds(d.seconds.round()),
};

/// Search accuracy and duration difference, as chip rows that wrap.
class _Options extends StatelessWidget {
  const _Options({
    required this.accuracy,
    required this.duration,
    required this.enabled,
    required this.onAccuracy,
    required this.onDuration,
  });

  final DuplicateAccuracy accuracy;
  final DuplicateDuration duration;
  final bool enabled;
  final ValueChanged<DuplicateAccuracy> onAccuracy;
  final ValueChanged<DuplicateDuration> onDuration;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(
        top: StashTokens.space3,
        bottom: StashTokens.space2,
      ),
      child: Semantics(header: true, child: Text(text, style: t.labelLarge)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          label(l.dupesAccuracy),
          Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              for (final DuplicateAccuracy a in DuplicateAccuracy.values)
                StashChip(
                  key: ValueKey<String>('dupes-accuracy-${a.name}'),
                  label: _accuracyLabel(l, a),
                  selected: a == accuracy,
                  onSelected: enabled ? (bool _) => onAccuracy(a) : null,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space2),
            child: Text(
              l.dupesAccuracyNote,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
          label(l.dupesDuration),
          Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              for (final DuplicateDuration d in DuplicateDuration.values)
                StashChip(
                  key: ValueKey<String>('dupes-duration-${d.name}'),
                  label: _durationLabel(l, d),
                  selected: d == duration,
                  onSelected: enabled ? (bool _) => onDuration(d) : null,
                ),
            ],
          ),
          const SizedBox(height: StashTokens.space2),
        ],
      ),
    );
  }
}

/// A line of text (a note or the count heading).
class _Note extends StatelessWidget {
  const _Note({super.key, required this.text, this.icon, this.header = false});

  final String text;
  final IconData? icon;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Widget body = Text(
      text,
      style: header
          ? t.titleSmall
          : t.bodySmall?.copyWith(color: icon == null ? p.textMuted : null),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space4,
        StashTokens.space1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
            const SizedBox(width: StashTokens.space2),
          ],
          Expanded(child: header ? Semantics(header: true, child: body) : body),
        ],
      ),
    );
  }
}

/// "Set 3 · 2 scenes" above a group.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    super.key,
    required this.index,
    required this.count,
    required this.codecsDiffer,
  });

  final int index;
  final int count;
  final bool codecsDiffer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String text = <String>[
      l.dupesGroup(index + 1, count),
      if (codecsDiffer) l.dupesCodecsDiffer,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space5,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// One scene: tap ticks it; "⋮" plays, merges or deletes it.
class _SceneRow extends StatelessWidget {
  const _SceneRow({
    super.key,
    required this.scene,
    required this.ticked,
    required this.image,
    required this.writable,
    required this.onTap,
    required this.onPlay,
    required this.onMerge,
    required this.onDelete,
  });

  final DuplicateScene scene;
  final bool ticked;
  final ImageProvider<Object>? image;
  final bool writable;
  final VoidCallback onTap;
  final VoidCallback onPlay;
  final VoidCallback? onMerge;
  final VoidCallback onDelete;

  String _meta(AppLocalizations l, {bool spoken = false}) {
    final DuplicateFile? f = scene.primary;
    final List<String> parts = <String>[
      if (f != null) ...<String>[
        BrowseStrings.duration(f.durationSeconds),
        BrowseStrings.bytes(l, f.sizeBytes.toDouble()),
        spoken
            ? SpokenForms.dimensions(l, f.width, f.height)
            : '${f.width}×${f.height}',
        l.dupesBitrate((f.bitRate / 1e6).toStringAsFixed(2)),
        if (f.videoCodec.isNotEmpty) f.videoCodec,
      ],
      if (scene.files.length > 1) l.dupesFiles(scene.files.length),
      if (scene.organized) l.dupesOrganized,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String name = scene.displayName.isEmpty
        ? l.mergeUntitled(scene.id)
        : scene.displayName;
    return MediaListRow(
      title: name,
      subtitle: scene.primary?.path,
      meta: _meta(l),
      metaSpoken: _meta(l, spoken: true),
      placeholderSeed: scene.id,
      image: image,
      selectionMode: true,
      selected: ticked,
      onTap: onTap,
      trailing: <Widget>[
        PopupMenuButton<String>(
          key: ValueKey<String>('dupes-menu-${scene.id}'),
          tooltip: l.dupesSceneActions(name),
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (String v) => switch (v) {
            'play' => onPlay(),
            'merge' => onMerge?.call(),
            'delete' => onDelete(),
            _ => null,
          },
          itemBuilder: (BuildContext _) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              key: const ValueKey<String>('dupes-play'),
              value: 'play',
              child: ListTile(
                leading: const Icon(Icons.play_arrow_rounded),
                title: Text(l.dupesPlay),
              ),
            ),
            PopupMenuItem<String>(
              key: const ValueKey<String>('dupes-merge'),
              value: 'merge',
              enabled: writable && onMerge != null,
              child: ListTile(
                leading: const Icon(Icons.merge_type_rounded),
                title: Text(l.dupesMergeInto),
              ),
            ),
            PopupMenuItem<String>(
              key: const ValueKey<String>('dupes-delete'),
              value: 'delete',
              enabled: writable,
              child: ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: Text(l.dupesDelete),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The app bar's "Select" menu: tick helpers and the codec rule.
class _SelectMenu extends StatelessWidget {
  const _SelectMenu({
    required this.enabled,
    required this.onlyMatchingCodecs,
    required this.onPick,
    required this.onOnlyMatchingCodecs,
  });

  final bool enabled;
  final bool onlyMatchingCodecs;
  final ValueChanged<DuplicatePick?> onPick;
  final ValueChanged<bool> onOnlyMatchingCodecs;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    PopupMenuItem<String> item(String value, String label, IconData icon) =>
        PopupMenuItem<String>(
          key: ValueKey<String>('dupes-pick-$value'),
          value: value,
          child: ListTile(leading: Icon(icon), title: Text(label)),
        );
    return PopupMenuButton<String>(
      key: const ValueKey<String>('dupes-select-menu'),
      tooltip: l.dupesSelect,
      enabled: enabled,
      icon: const Icon(Icons.checklist_rounded),
      onSelected: (String v) {
        if (v == 'codecs') {
          onOnlyMatchingCodecs(!onlyMatchingCodecs);
          return;
        }
        onPick(
          DuplicatePick.values
              .where((DuplicatePick p) => p.name == v)
              .firstOrNull,
        );
      },
      itemBuilder: (BuildContext _) => <PopupMenuEntry<String>>[
        item('none', l.dupesPickNone, Icons.deselect_rounded),
        item(
          DuplicatePick.allButLargestResolution.name,
          l.dupesPickResolution,
          Icons.high_quality_outlined,
        ),
        item(
          DuplicatePick.allButLargestFile.name,
          l.dupesPickLargest,
          Icons.sd_storage_outlined,
        ),
        item(
          DuplicatePick.keepOldest.name,
          l.dupesPickOldest,
          Icons.history_rounded,
        ),
        item(
          DuplicatePick.keepNewest.name,
          l.dupesPickNewest,
          Icons.update_rounded,
        ),
        const PopupMenuDivider(),
        CheckedPopupMenuItem<String>(
          key: const ValueKey<String>('dupes-pick-codecs'),
          value: 'codecs',
          checked: onlyMatchingCodecs,
          child: Text(l.dupesOnlyMatchingCodecs),
        ),
      ],
    );
  }
}

/// Bottom bar while scenes are ticked: the count, Edit and Delete.
class _TickedBar extends StatelessWidget {
  const _TickedBar({
    required this.count,
    required this.enabled,
    required this.onEdit,
    required this.onDelete,
  });

  final int count;
  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        border: Border(top: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StashTokens.space3,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              Semantics(
                liveRegion: true,
                child: Text(
                  l.dupesTicked(count, EditStrings.number(l, count)),
                  key: const ValueKey<String>('dupes-ticked'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  StashButton(
                    key: const ValueKey<String>('dupes-edit'),
                    label: l.dupesEdit,
                    icon: Icons.edit_note_rounded,
                    variant: StashButtonVariant.tonal,
                    onPressed: enabled ? onEdit : null,
                  ),
                  StashButton(
                    key: const ValueKey<String>('dupes-delete-ticked'),
                    label: l.dupesDelete,
                    icon: Icons.delete_outline_rounded,
                    variant: StashButtonVariant.danger,
                    onPressed: enabled ? onDelete : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
