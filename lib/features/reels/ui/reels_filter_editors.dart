/// The Reels Filter window's row editors (D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`): Length, Orientation,
/// Recently added, More filters with its yes / no rows, Rating and
/// Resolution, and the window parts they share (choice rows, a row that
/// opens an editor, the small note line). Browse's Condition field is in
/// `reels_filter_menu.dart`.
/// Every change applies at once (D229).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, TextInputFormatter;

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/browse_filter_domain.dart' show CriterionModifier;
import '../../browse/ui/browse_strings.dart';
import '../domain/reels_picks.dart';
import 'reels_filter_labels.dart';
import 'reels_filter_menu.dart';
import 'reels_sheets.dart' show ReelsSwitch;

/// A small muted line of the window (counts, notes).
class ReelsFilterNote extends StatelessWidget {
  const ReelsFilterNote(this.text, {super.key, this.accent = false});

  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: accent
            ? Theme.of(context).colorScheme.primary
            : StashPalette.of(context).textTertiary,
      ),
    ),
  );
}

/// One choice of a group: the window row with the fill, bold label and
/// accent check of the selected one (as the sort window).
class ReelsFilterChoice extends StatelessWidget {
  const ReelsFilterChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.sub,
  });

  final String label;
  final String? sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return AnchoredWindowRow(
      onTap: onTap,
      selected: selected,
      showCheck: selected,
      semanticLabel: sub == null ? label : '$label, $sub',
      child: _RowText(
        label: label,
        sub: sub,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 14.5,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

/// A row that opens an editor (or holds a switch): the row's icon, its
/// name and a line under it, the accent dot while its filter is set, and
/// the chevron, the switch or the fold arrow at the end.
class ReelsFilterNavRow extends StatelessWidget {
  const ReelsFilterNavRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.sub,
    this.set = false,
    this.switchValue,
    this.folded,
    this.enabled = true,
    this.chevron = true,
  });

  final String label;
  final IconData? icon;
  final String? sub;

  /// The dot: the row's filter is set.
  final bool set;

  /// A switch at the end instead of the chevron (Favorites, Unwatched).
  final bool? switchValue;

  /// A fold arrow at the end instead of the chevron (More sizes): true
  /// while folded.
  final bool? folded;
  final bool enabled;

  /// The chevron of a row that opens a view (off for one that opens a
  /// form in place).
  final bool chevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final Color accent = Theme.of(context).colorScheme.primary;
    final String said = sub == null ? label : '$label, $sub';
    return AnchoredWindowRow(
      onTap: onTap,
      enabled: enabled,
      toggled: switchValue,
      semanticLabel: set ? l.reelsFilterRowInUse(said) : said,
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 22, color: p.textMuted),
            const SizedBox(width: StashTokens.space3),
          ],
          Expanded(
            child: _RowText(
              label: label,
              sub: sub,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5),
            ),
          ),
          if (set) ...<Widget>[
            const SizedBox(width: StashTokens.space2),
            Container(
              key: ValueKey<String>('reels-filter-dot-$label'),
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
          ],
          const SizedBox(width: StashTokens.space2),
          if (switchValue case final bool on)
            ReelsSwitch(value: on)
          else if (folded case final bool f)
            Icon(
              f ? Icons.expand_more_rounded : Icons.expand_less_rounded,
              size: 20,
              color: p.textTertiary,
            )
          else if (chevron)
            Icon(Icons.chevron_right_rounded, size: 20, color: p.textTertiary),
        ],
      ),
    );
  }
}

class _RowText extends StatelessWidget {
  const _RowText({required this.label, required this.style, this.sub});

  final String label;
  final String? sub;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
      if (sub case final String s)
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            s,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              color: StashPalette.of(context).textTertiary,
            ),
          ),
        ),
    ],
  );
}

/// Length: the presets, then a custom range in whole seconds.
class ReelsLengthEditor extends StatefulWidget {
  const ReelsLengthEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  State<ReelsLengthEditor> createState() => _ReelsLengthEditorState();
}

class _ReelsLengthEditorState extends State<ReelsLengthEditor> {
  /// Custom range chosen while both fields are still empty.
  bool _custom = false;
  late final TextEditingController _from = TextEditingController(
    text: '${widget.picks.length?.min ?? ''}',
  );
  late final TextEditingController _to = TextEditingController(
    text: '${widget.picks.length?.max ?? ''}',
  );

  /// The Length this editor sent last and has not seen come back yet
  /// (a choice, a key in a field); a change that is not it came from
  /// outside.
  bool _waiting = false;
  ReelsLength? _sent;

  @override
  void didUpdateWidget(ReelsLengthEditor old) {
    super.didUpdateWidget(old);
    final ReelsLength? now = widget.picks.length;
    final bool ours = _waiting && now == _sent;
    if (ours) _waiting = false;
    // Cleared from outside (the view's Clear, the chip's cross): Custom
    // range is no longer chosen and the fields empty.
    if (!ours && now == null && old.picks.length != null) {
      _custom = false;
      _from.clear();
      _to.clear();
    }
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _set(ReelsLength? length) {
    _waiting = true;
    _sent = length;
    widget.onPicks(widget.picks.copyWith(length: length));
  }

  void _typed() {
    final int? min = int.tryParse(_from.text.trim());
    final int? max = int.tryParse(_to.text.trim());
    final ReelsLength r = ReelsLength.range(min: min, max: max);
    _set(r.isEmpty ? null : r);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ReelsLength? len = widget.picks.length;
    final bool custom = _custom || (len != null && len.isCustom);
    final int? under = custom ? null : len?.under;
    Widget field(TextEditingController c, String label, String key) => Expanded(
      child: TextField(
        key: ValueKey<String>(key),
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(labelText: label),
        onChanged: (_) => _typed(),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsFilterChoice(
          key: const ValueKey<String>('reels-length-any'),
          label: l.reelsFilterAnyLength,
          selected: !custom && under == null,
          onTap: () {
            setState(() => _custom = false);
            _set(null);
          },
        ),
        for (final int s in ReelsLength.presets)
          ReelsFilterChoice(
            key: ValueKey<String>('reels-length-$s'),
            label: reelsUnderLabel(l, s),
            selected: under == s,
            onTap: () {
              setState(() => _custom = false);
              _set(ReelsLength.under(s));
            },
          ),
        ReelsFilterChoice(
          key: const ValueKey<String>('reels-length-custom'),
          label: l.reelsFilterCustomRange,
          sub: l.reelsFilterCustomRangeSub,
          selected: custom,
          onTap: () {
            if (custom) {
              setState(() => _custom = false);
              _set(null);
              return;
            }
            setState(() => _custom = true);
            _from.clear();
            _to.clear();
            _set(null);
          },
        ),
        if (custom)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
            child: Row(
              children: <Widget>[
                field(_from, l.browseEditorFrom, 'reels-length-from'),
                const SizedBox(width: StashTokens.space4),
                field(_to, l.browseEditorTo, 'reels-length-to'),
              ],
            ),
          ),
      ],
    );
  }
}

/// Orientation: Any, Portrait, Landscape, Square.
class ReelsOrientationEditor extends StatelessWidget {
  const ReelsOrientationEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsFilterChoice(
          key: const ValueKey<String>('reels-orientation-any'),
          label: l.reelsFilterAnyOrientation,
          selected: picks.orientation == null,
          onTap: () => onPicks(picks.copyWith(orientation: null)),
        ),
        for (final String o in reelsOrientations)
          ReelsFilterChoice(
            key: ValueKey<String>('reels-orientation-$o'),
            label: reelsOrientationLabel(l, o),
            selected: picks.orientation == o,
            onTap: () => onPicks(picks.copyWith(orientation: o)),
          ),
      ],
    );
  }
}

/// Recently added: Any time, the last 7, 30 or 90 days.
class ReelsRecentEditor extends StatelessWidget {
  const ReelsRecentEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsFilterChoice(
          key: const ValueKey<String>('reels-recent-any'),
          label: l.reelsFilterAnyTime,
          selected: picks.recentDays == null,
          onTap: () => onPicks(picks.copyWith(recentDays: null)),
        ),
        for (final int d in reelsRecentChoices)
          ReelsFilterChoice(
            key: ValueKey<String>('reels-recent-$d'),
            label: l.reelsFilterLastDays('$d'),
            selected: picks.recentDays == d,
            onTap: () => onPicks(picks.copyWith(recentDays: d)),
          ),
      ],
    );
  }
}

/// More filters: every row opens its editor; none is greyed out (D253
/// owner).
class ReelsMoreList extends StatelessWidget {
  const ReelsMoreList({super.key, required this.picks, required this.onOpen});

  final ReelsPicks picks;
  final ValueChanged<ReelsFilterView> onOpen;

  bool _set(ReelsFilterView v) => switch (v) {
    ReelsFilterView.rating => picks.rating != null,
    ReelsFilterView.resolution => picks.resolution != null,
    _ => v.flag != null && picks.flags.containsKey(v.flag),
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final ReelsFilterView v in ReelsFilterView.moreRows)
          ReelsFilterNavRow(
            key: ValueKey<String>('reels-more-${v.name}'),
            label: reelsFilterViewTitle(l, v),
            set: _set(v),
            onTap: () => onOpen(v),
          ),
      ],
    );
  }
}

/// A yes / no row of More filters: Any, Yes, No.
class ReelsFlagEditor extends StatelessWidget {
  const ReelsFlagEditor({
    super.key,
    required this.flag,
    required this.picks,
    required this.onPicks,
  });

  final ReelsFlag flag;
  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool? v = picks.flags[flag];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsFilterChoice(
          key: ValueKey<String>('reels-flag-${flag.field}-any'),
          label: l.browseFilterAny,
          selected: v == null,
          onTap: () => onPicks(picks.withFlag(flag, null)),
        ),
        ReelsFilterChoice(
          key: ValueKey<String>('reels-flag-${flag.field}-yes'),
          label: l.browseEditorYes,
          selected: v == true,
          onTap: () => onPicks(picks.withFlag(flag, true)),
        ),
        ReelsFilterChoice(
          key: ValueKey<String>('reels-flag-${flag.field}-no'),
          label: l.browseEditorNo,
          selected: v == false,
          onTap: () => onPicks(picks.withFlag(flag, false)),
        ),
      ],
    );
  }
}

/// Rating: Condition (greater than, is, less than), the stars (a tap on
/// the star that is set clears it), and Clear rating while one is set.
class ReelsRatingEditor extends StatefulWidget {
  const ReelsRatingEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  State<ReelsRatingEditor> createState() => _ReelsRatingEditorState();
}

class _ReelsRatingEditorState extends State<ReelsRatingEditor> {
  /// The condition chosen before any star.
  CriterionModifier _modifier = CriterionModifier.greaterThan;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ReelsRating? r = widget.picks.rating;
    final CriterionModifier m = r?.modifier ?? _modifier;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsConditionField<CriterionModifier>(
          value: m,
          values: ReelsRating.modifiers,
          label: (CriterionModifier v) => BrowseStrings.modifier(l, v),
          onChanged: (CriterionModifier v) {
            setState(() => _modifier = v);
            if (r != null) {
              widget.onPicks(
                widget.picks.copyWith(rating: ReelsRating(v, r.value100)),
              );
            }
          },
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AnchoredWindowLook.rowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l.browseEditorValue,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                RatingStars(
                  key: const ValueKey<String>('reels-rating-stars'),
                  rating100: r?.value100 ?? 0,
                  showNumber: false,
                  tapAgainClears: true,
                  semanticLabel: l.browseCritRating,
                  valueLabelBuilder: (int v) =>
                      l.browseEditorStars((v / 20).round()),
                  size: StashTokens.iconMd,
                  onChanged: (int? v) => widget.onPicks(
                    widget.picks.copyWith(
                      rating: v == null || v <= 0 ? null : ReelsRating(m, v),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (r != null)
          AnchoredWindowRow(
            key: const ValueKey<String>('reels-rating-clear'),
            onTap: () => widget.onPicks(widget.picks.copyWith(rating: null)),
            semanticLabel: l.reelsFilterClearRating,
            child: Text(
              l.reelsFilterClearRating,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 14.5,
              ),
            ),
          ),
      ],
    );
  }
}

/// Resolution (D253): Condition (at least first, then is, is not, less
/// than), one line saying what Stash matches, Any resolution, the usual
/// sizes (360p to 4K), then More sizes, folded until opened or until one
/// of them is set.
class ReelsResolutionEditor extends StatefulWidget {
  const ReelsResolutionEditor({
    super.key,
    required this.picks,
    required this.onPicks,
  });

  final ReelsPicks picks;
  final ValueChanged<ReelsPicks> onPicks;

  @override
  State<ReelsResolutionEditor> createState() => _ReelsResolutionEditorState();
}

class _ReelsResolutionEditorState extends State<ReelsResolutionEditor> {
  ReelsResolutionMatch _match = ReelsResolutionMatch.atLeast;
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ReelsResolution? r = widget.picks.resolution;
    final ReelsResolutionMatch m = r?.match ?? _match;
    final bool inMore = r != null && !r.size.usual;
    final bool open = _more || inMore;
    Widget size(ReelsResolutionSize s) => ReelsFilterChoice(
      key: ValueKey<String>('reels-res-${s.wire}'),
      label: s.label,
      sub: s.wire == 'VR_HD' ? l.reelsFilterPartOf4k : null,
      selected: r?.size == s,
      onTap: () => widget.onPicks(
        widget.picks.copyWith(resolution: ReelsResolution(m, s)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ReelsConditionField<ReelsResolutionMatch>(
          value: m,
          values: ReelsResolutionMatch.values,
          label: (ReelsResolutionMatch v) => reelsResolutionMatchLabel(l, v),
          onChanged: (ReelsResolutionMatch v) {
            setState(() => _match = v);
            if (r != null) {
              widget.onPicks(
                widget.picks.copyWith(resolution: ReelsResolution(v, r.size)),
              );
            }
          },
        ),
        ReelsFilterNote(reelsResolutionLine(l, r)),
        ReelsFilterChoice(
          key: const ValueKey<String>('reels-res-any'),
          label: l.reelsFilterAnyResolution,
          selected: r == null,
          onTap: () => widget.onPicks(widget.picks.copyWith(resolution: null)),
        ),
        for (final ReelsResolutionSize s in ReelsResolutionSize.all)
          if (s.usual) size(s),
        ReelsFilterNavRow(
          key: const ValueKey<String>('reels-res-more'),
          label: l.reelsFilterMoreSizes,
          sub: open ? null : l.reelsFilterMoreSizesSub,
          folded: !open,
          // A size under it is set: it stays open (never dimmed).
          onTap: () {
            if (!inMore) setState(() => _more = !_more);
          },
        ),
        if (open)
          for (final ReelsResolutionSize s in ReelsResolutionSize.all)
            if (!s.usual) size(s),
      ],
    );
  }
}
