/// Player picker sheets: captions, audio track, stream and quality
/// (prototype `player.js` `radioSheet`: a bottom sheet of rows, the chosen
/// row in accent with a check).
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_sheet.dart';

/// One selectable row.
class PlayerOption<T> {
  const PlayerOption({
    required this.id,
    required this.label,
    required this.value,
    this.selected = false,
    this.detail,
    this.enabled = true,
  });

  /// Stable key suffix (`player-option-<id>`).
  final String id;
  final String label;
  final T value;
  final bool selected;

  /// Current value shown at the row's end (YouTube settings rows:
  /// "Quality   Auto").
  final String? detail;

  /// False greys the row and ignores taps (a write while offline).
  final bool enabled;
}

/// A titled group of rows.
class PlayerOptionSection<T> {
  const PlayerOptionSection({this.heading, required this.options});
  final String? heading;
  final List<PlayerOption<T>> options;
}

/// The row the user picked (its value may be null, e.g. captions off).
class PlayerChoice<T> {
  const PlayerChoice(this.value);
  final T value;
}

/// Shows a picker; null when dismissed. [emptyMessage] is shown when no
/// section has rows.
Future<PlayerChoice<T>?> showPlayerOptions<T>(
  BuildContext context, {
  required String title,
  required List<PlayerOptionSection<T>> sections,
  String? emptyMessage,
  Widget? header,
}) => showBrowseSheet<PlayerChoice<T>>(
  context,
  title: title,
  body: (BuildContext sheet) {
    final StashPalette p = StashPalette.of(sheet);
    final TextTheme t = Theme.of(sheet).textTheme;
    final bool empty = sections.every(
      (PlayerOptionSection<T> s) => s.options.isEmpty,
    );
    if (empty) {
      return Padding(
        padding: const EdgeInsets.all(StashTokens.space4),
        child: Text(
          emptyMessage ?? '',
          key: const ValueKey<String>('player-options-empty'),
          style: t.bodyMedium?.copyWith(color: p.textMuted),
        ),
      );
    }
    // Scrolls when the rows outgrow the sheet (landscape phones, 200 %
    // text).
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ?header,
          for (final PlayerOptionSection<T> s in sections)
            if (s.options.isNotEmpty) ...<Widget>[
              if (s.heading != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    StashTokens.space4,
                    StashTokens.space3,
                    StashTokens.space4,
                    StashTokens.space1,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.heading!,
                      style: t.labelMedium?.copyWith(color: p.textMuted),
                    ),
                  ),
                ),
              for (final PlayerOption<T> o in s.options)
                _OptionRow(
                  key: ValueKey<String>('player-option-${o.id}'),
                  label: o.label,
                  detail: o.detail,
                  selected: o.selected,
                  onTap: o.enabled
                      ? () => Navigator.of(sheet).pop(PlayerChoice<T>(o.value))
                      : null,
                ),
            ],
        ],
      ),
    );
  },
);

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextStyle? style = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: onTap == null
          ? p.textMuted
          : selected
          ? p.accentText
          : p.textPrimary,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    );
    return StashPressable(
      onTap: onTap,
      semanticLabel: detail == null ? label : '$label, $detail',
      selected: selected,
      excludeSemantics: true,
      borderRadius: BorderRadius.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(label, style: style)),
              if (detail != null)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: StashTokens.space2,
                    ),
                    child: Text(
                      detail!,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: p.textMuted),
                    ),
                  ),
                ),
              if (selected)
                Icon(
                  Icons.check_rounded,
                  color: p.action,
                  size: StashTokens.iconSm,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
