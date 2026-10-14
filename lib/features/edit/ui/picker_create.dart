/// Creating a missing item from a picker (D93 3 B, generalised for every
/// kind by the create-from-picker decision D101): a short confirm with the
/// name editable, a warning when a very similar name is already among the
/// names the picker loaded (≤ 40, no extra scans), and — for a performer
/// whose name matches an existing one — the disambiguation the server
/// needs to allow it.
///
/// The tag picker's own dialog is this one ([showPickerCreateConfirm]
/// with the `tag-picker-create` key prefix), so every kind asks the same
/// way; the performer, studio, group and gallery pickers
/// ([LinkPickerBody]) use it with the `edit-picker-create` prefix.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/edit_source.dart';
import 'edit_strings.dart';

/// What the create confirm answered: a new name to create, or the similar
/// item the user chose to use instead. Null: cancelled.
sealed class PickerCreateChoice {
  const PickerCreateChoice();
}

/// Create a new item with [name]; [disambiguation] is only ever set for a
/// performer (the server refuses a same-name performer without one).
final class PickerCreateNew extends PickerCreateChoice {
  const PickerCreateNew(this.name, {this.disambiguation = ''});

  final String name;
  final String disambiguation;
}

/// Use the similar item that already exists instead of creating.
final class PickerCreateUse extends PickerCreateChoice {
  const PickerCreateUse(this.pick);

  final EditPick pick;
}

/// The create confirm, shared by every picker. [keyPrefix] names the
/// widget keys (`<prefix>-confirm`, `-name`, `-disambig`, `-similar`,
/// `-similar-detail`, `-use`, `-ok`, `-cancel`). [loaded] are the names
/// the picker already has (≤ 40): the warning is recomputed from the
/// name being typed against them, so it follows an edit, and no extra
/// read happens.
Future<PickerCreateChoice?> showPickerCreateConfirm(
  BuildContext context, {
  required EditEntity kind,
  required String initial,
  List<EditPick> loaded = const <EditPick>[],
  String keyPrefix = 'edit-picker-create',
}) => showDialog<PickerCreateChoice>(
  context: context,
  builder: (BuildContext _) => _PickerCreateDialog(
    kind: kind,
    initial: initial,
    loaded: loaded,
    keyPrefix: keyPrefix,
  ),
);

class _PickerCreateDialog extends StatefulWidget {
  const _PickerCreateDialog({
    required this.kind,
    required this.initial,
    required this.loaded,
    required this.keyPrefix,
  });

  final EditEntity kind;
  final String initial;
  final List<EditPick> loaded;
  final String keyPrefix;

  @override
  State<_PickerCreateDialog> createState() => _PickerCreateDialogState();
}

class _PickerCreateDialogState extends State<_PickerCreateDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial,
  );
  final TextEditingController _disambig = TextEditingController();
  late final Listenable _typed = Listenable.merge(<Listenable>[
    _name,
    _disambig,
  ]);

  @override
  void dispose() {
    _name.dispose();
    _disambig.dispose();
    super.dispose();
  }

  /// The line under a similar name that tells twins apart: a performer's
  /// disambiguation, when the search answer carried it. Null: nothing
  /// more to show.
  String? _similarDetail(EditPick similar) {
    if (widget.kind != EditEntity.performer) return null;
    final String? d = similar.disambiguation?.trim();
    return d == null || d.isEmpty ? null : d;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String kind = EditStrings.kind(l, widget.kind);
    // A same-name performer needs a disambiguation (the server rule); the
    // field shows whenever a similar name was loaded, and is required for
    // the same name.
    final bool performer = widget.kind == EditEntity.performer;
    return AnimatedBuilder(
      animation: _typed,
      builder: (BuildContext _, Widget? _) {
        final String typed = _name.text.trim();
        final EditPick? similar = similarPick(typed, widget.loaded);
        final bool sameName =
            similar != null && foldName(typed) == foldName(similar.name);
        final bool needDisambig =
            performer && sameName && _disambig.text.trim().isEmpty;
        final String? detail = similar == null ? null : _similarDetail(similar);
        return AlertDialog(
          key: ValueKey<String>('${widget.keyPrefix}-confirm'),
          title: Text(l.editPickerCreateTitle(kind)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(l.editPickerCreateBody),
                if (similar != null) ...<Widget>[
                  const SizedBox(height: StashTokens.space3),
                  Container(
                    key: ValueKey<String>('${widget.keyPrefix}-similar'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: StashTokens.space3,
                      vertical: StashTokens.space2,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: p.queued),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(StashTokens.radiusMd),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l.editPickerCreateSimilar(kind, similar.name),
                          style: t.bodySmall,
                        ),
                        if (detail != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: StashTokens.space1,
                            ),
                            child: Text(
                              detail,
                              key: ValueKey<String>(
                                '${widget.keyPrefix}-similar-detail',
                              ),
                              style: t.bodySmall?.copyWith(color: p.textMuted),
                            ),
                          ),
                        const SizedBox(height: StashTokens.space2),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: StashButton(
                            key: ValueKey<String>('${widget.keyPrefix}-use'),
                            label: l.editPickerCreateUseIt,
                            variant: StashButtonVariant.filled,
                            size: StashButtonSize.small,
                            onPressed: () => Navigator.of(
                              context,
                            ).pop(PickerCreateUse(similar)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: StashTokens.space3),
                TextField(
                  key: ValueKey<String>('${widget.keyPrefix}-name'),
                  controller: _name,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l.editFieldName),
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(200),
                  ],
                ),
                if (performer && similar != null) ...<Widget>[
                  const SizedBox(height: StashTokens.space3),
                  TextField(
                    key: ValueKey<String>('${widget.keyPrefix}-disambig'),
                    controller: _disambig,
                    decoration: InputDecoration(
                      labelText: l.editFieldDisambiguation,
                      helperText: sameName
                          ? l.editPickerCreateDisambiguationHint
                          : null,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(200),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              key: ValueKey<String>('${widget.keyPrefix}-cancel'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.commonCancel),
            ),
            StashButton(
              key: ValueKey<String>('${widget.keyPrefix}-ok'),
              label: similar == null
                  ? l.editCreate
                  : l.editPickerCreateAnyway,
              onPressed: typed.isEmpty || needDisambig
                  ? null
                  : () => Navigator.of(context).pop(
                      PickerCreateNew(
                        typed,
                        disambiguation: performer
                            ? _disambig.text.trim()
                            : '',
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------- similarity

/// The loaded name [q] looks like: equal after folding case, accents,
/// spaces and punctuation, one letter off, or equal to a loaded alias.
/// [loaded] is what the picker already has (≤ 40 names); no extra read
/// happens. Null when none looks similar. (The pickers' search carries
/// names only today, so aliases are checked when a pick has them; the
/// server itself still refuses an exact name or alias for tags, studios
/// and performers.)
EditPick? similarPick(String q, List<EditPick> loaded) {
  final String folded = foldName(q);
  if (folded.isEmpty) return null;
  EditPick? near;
  for (final EditPick p in loaded) {
    final String other = foldName(p.name);
    if (other.isNotEmpty) {
      if (other == folded) return p;
      if (near == null && oneLetterOff(folded, other)) near = p;
    }
    for (final String alias in p.aliases) {
      if (foldName(alias) == folded) return p;
    }
  }
  return near;
}

/// [name] with case, accent, space and punctuation differences removed,
/// so "Mía Wong" and "mia-wong" fold to one word. Non-Latin scripts are
/// kept as they are.
String foldName(String name) {
  final StringBuffer out = StringBuffer();
  for (final int rune in name.toLowerCase().runes) {
    if (rune < 128) {
      final bool word =
          (rune >= 97 && rune <= 122) || (rune >= 48 && rune <= 57);
      if (word) out.writeCharCode(rune);
      continue;
    }
    final String ch = String.fromCharCode(rune);
    out.write(_foldAccents[ch] ?? ch);
  }
  return out.toString();
}

/// Folded names one letter off (one substitution, an adjacent swap, or
/// one missing/extra letter), for names of 5+ letters.
bool oneLetterOff(String a, String b) {
  if (a == b) return true;
  if (a.length < 5 || b.length < 5) return false;
  if ((a.length - b.length).abs() > 1) return false;
  if (a.length == b.length) {
    int first = -1;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      if (a[i] == b[i]) continue;
      diff++;
      if (first < 0) first = i;
      if (diff > 2) return false;
    }
    if (diff <= 1) return true;
    return b[first] == a[first + 1] && b[first + 1] == a[first];
  }
  final String longer = a.length > b.length ? a : b;
  final String shorter = a.length > b.length ? b : a;
  int i = 0;
  int j = 0;
  bool skipped = false;
  while (i < longer.length && j < shorter.length) {
    if (longer[i] == shorter[j]) {
      i++;
      j++;
      continue;
    }
    if (skipped) return false;
    skipped = true;
    i++;
  }
  return true;
}

/// Accented Latin letters folded to their plain form (lowercase; the
/// input is lowercased first). Covers the letters European names use.
const Map<String, String> _foldAccents = <String, String>{
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a',
  'ă': 'a', 'ą': 'a', 'æ': 'ae',
  'ç': 'c', 'ć': 'c', 'č': 'c', 'ď': 'd',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ĕ': 'e', 'ė': 'e',
  'ę': 'e', 'ě': 'e',
  'ğ': 'g', 'ġ': 'g', 'ģ': 'g',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'į': 'i', 'ı': 'i',
  'ł': 'l', 'ĺ': 'l', 'ľ': 'l', 'ņ': 'n', 'ń': 'n', 'ň': 'n', 'ñ': 'n',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'ō': 'o',
  'ő': 'o', 'œ': 'oe',
  'ř': 'r', 'ŕ': 'r', 'ś': 's', 'š': 's', 'ş': 's', 'ß': 'ss',
  'ť': 't', 'ţ': 't',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ů': 'u', 'ű': 'u',
  'ý': 'y', 'ÿ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z',
};
