import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/criterion.dart';
import '../domain/criterion_modifier.dart';
import '../domain/criterion_registry.dart';
import '../model/browse_kind.dart';
import '../state/criteria_catalog.dart';
import 'browse_sheet.dart';
import 'browse_strings.dart';
import 'criterion_id_picker.dart';

/// Height the id pick list scrolls in when the editor sits inline.
const double _inlinePickerListHeight = 240;

/// Opens the editor for one criterion (prototype `openCriterionSubSheet`)
/// and returns the edited criterion, or null when cancelled.
Future<Criterion?> showCriterionEditor(
  BuildContext context, {
  required BrowseKind kind,
  required CuratedCriterion criterion,
  Criterion? existing,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  final GlobalKey<CriterionEditorState> key = GlobalKey<CriterionEditorState>();
  return showBrowseSheet<Criterion>(
    context,
    title: BrowseStrings.criterionLabel(l, kind, criterion.id),
    // A pick list of names is long content (page / side panel); the
    // other editors are a small form with Cancel / Apply (dialog).
    kind: criterion.editor == CriterionEditorType.ids
        ? StashWindowKind.page
        : StashWindowKind.dialog,
    body: (BuildContext c) => CriterionEditor(
      key: key,
      kind: kind,
      criterion: criterion,
      existing: existing,
    ),
    footer: (BuildContext c) => Wrap(
      alignment: WrapAlignment.end,
      spacing: StashTokens.space2,
      runSpacing: StashTokens.space2,
      children: <Widget>[
        StashButton(
          label: l.browseCancel,
          variant: StashButtonVariant.text,
          onPressed: () => Navigator.of(c).pop(),
        ),
        StashButton(
          key: const ValueKey<String>('criterion-apply'),
          label: l.browseEditorApply,
          variant: StashButtonVariant.filled,
          onPressed: () {
            final Criterion? built = key.currentState?.submit();
            if (built != null) Navigator.of(c).pop(built);
          },
        ),
      ],
    ),
  );
}

/// Editor body for one criterion. [submit] validates and builds the
/// criterion through the browse domain types (or shows the problem inline
/// and returns null).
class CriterionEditor extends ConsumerStatefulWidget {
  const CriterionEditor({
    super.key,
    required this.kind,
    required this.criterion,
    this.existing,
    this.onChanged,
    this.onCleared,
  });

  final BrowseKind kind;
  final CuratedCriterion criterion;
  final Criterion? existing;

  /// Inline mode (D90 1a B): the editor lives under its filter row, has no
  /// Apply button of its own and calls this with the built criterion after
  /// every edit that gives a valid one. Null = the dialog / page editor
  /// that returns its result through [CriterionEditorState.submit].
  final ValueChanged<Criterion>? onChanged;

  /// Inline mode: "Any" was picked on a yes/no editor, so the criterion
  /// should be removed.
  final VoidCallback? onCleared;

  @override
  ConsumerState<CriterionEditor> createState() => CriterionEditorState();
}

class CriterionEditorState extends ConsumerState<CriterionEditor> {
  late CriterionModifier? _modifier;
  final TextEditingController _v1 = TextEditingController();
  final TextEditingController _v2 = TextEditingController();
  bool _bool = true;

  /// Inline yes/no editors also have "Any" (no criterion) as a choice.
  bool _any = false;
  int _stars1 = 0;
  int _stars2 = 0;
  final List<IdLabel> _ids = <IdLabel>[];
  bool _subItems = false;
  String? _resolution;
  final Set<String> _enumValues = <String>{};
  String? _error;

  CriterionSpec get _spec => widget.criterion.spec;
  CriterionEditorType get _type => widget.criterion.editor;

  List<CriterionModifier> get _modifiers => switch (_type) {
    CriterionEditorType.boolean ||
    CriterionEditorType.flag ||
    CriterionEditorType.orientation => const <CriterionModifier>[],
    _ => _spec.allowedModifiers,
  };

  @override
  void initState() {
    super.initState();
    _modifier = _defaultModifier();
    _prefill(widget.existing);
    _any = _inline && widget.existing == null;
  }

  bool get _inline => widget.onChanged != null;

  /// Inline mode: tells the panel about the edit, when it built a valid
  /// criterion (silent: no error text while the value is half typed).
  void _changed() {
    final ValueChanged<Criterion>? cb = widget.onChanged;
    if (cb == null) return;
    final (Criterion? out, String? error) = _build();
    // A half-filled editor stays quiet; a value that can't be read says so
    // right away (there is no Apply button to press).
    final AppLocalizations l = AppLocalizations.of(context);
    final bool quiet =
        error == l.browseEditorEmptyValue ||
        error == l.browseEditorPickRequired;
    final String? shown = quiet ? null : error;
    if (shown != _error) setState(() => _error = shown);
    if (error == null && out != null) cb(out);
  }

  CriterionModifier? _defaultModifier() {
    final List<CriterionModifier> m = _modifiers;
    if (m.isEmpty) return null;
    final CriterionModifier preferred = switch (_type) {
      CriterionEditorType.text => CriterionModifier.includes,
      CriterionEditorType.ids ||
      CriterionEditorType.gender => CriterionModifier.includes,
      CriterionEditorType.number ||
      CriterionEditorType.rating ||
      CriterionEditorType.duration ||
      CriterionEditorType.date => CriterionModifier.greaterThan,
      _ => CriterionModifier.equals,
    };
    return m.contains(preferred) ? preferred : m.first;
  }

  void _prefill(Criterion? c) {
    switch (c) {
      case StringCriterion(:final modifier, :final value):
        _modifier = modifier;
        _v1.text = value ?? '';
      case NumberCriterion(:final modifier, :final value, :final value2):
        _modifier = modifier;
        if (_type == CriterionEditorType.rating) {
          _stars1 = ((value ?? 0) / 20).round();
          _stars2 = ((value2 ?? 0) / 20).round();
        } else if (_type == CriterionEditorType.duration) {
          _v1.text = value == null
              ? ''
              : BrowseStrings.duration(value.toDouble());
          _v2.text = value2 == null
              ? ''
              : BrowseStrings.duration(value2.toDouble());
        } else {
          _v1.text = value?.toString() ?? '';
          _v2.text = value2?.toString() ?? '';
        }
      case DateCriterion(:final modifier, :final value, :final value2):
        _modifier = modifier;
        _v1.text = value ?? '';
        _v2.text = value2 ?? '';
      case BooleanCriterion():
        _bool = c.toGraphQL() ?? true;
      case StringValueCriterion(:final value):
        _bool = value?.toLowerCase() == 'true';
      case IdsCriterion(:final modifier, :final items, :final depth):
        _modifier = modifier;
        _ids.addAll(items ?? const <IdLabel>[]);
        _subItems = depth != null && depth != 0;
      case ResolutionCriterion(:final modifier, :final value):
        _modifier = modifier;
        _resolution = value;
      case EnumListCriterion(:final modifier):
        if (modifier != null) _modifier = modifier;
        _enumValues.addAll(c.values);
      default:
        break;
    }
    if (_modifier != null && !_modifiers.contains(_modifier)) {
      _modifier = _defaultModifier();
    }
  }

  @override
  void dispose() {
    _v1.dispose();
    _v2.dispose();
    super.dispose();
  }

  bool get _needsValue => !(_modifier?.isNullCheck ?? false);
  bool get _needsSecond => _modifier?.usesSecondValue ?? false;

  /// Builds the criterion, or shows the problem and returns null.
  Criterion? submit() {
    final (Criterion? out, String? error) = _build();
    setState(() => _error = error);
    return error == null ? out : null;
  }

  (Criterion?, String?) _build() {
    final AppLocalizations l = AppLocalizations.of(context);
    final String id = _spec.id;
    final CriterionModifier? m = _modifier;
    String? error;
    Criterion? out;
    switch (_type) {
      case CriterionEditorType.text:
        if (_needsValue && _v1.text.trim().isEmpty) {
          error = l.browseEditorEmptyValue;
        } else {
          out = StringCriterion(
            id: id,
            modifier: m!,
            value: _needsValue ? _v1.text.trim() : null,
          );
        }
      case CriterionEditorType.number:
      case CriterionEditorType.duration:
        final bool isDuration = _type == CriterionEditorType.duration;
        num? parse(String s) =>
            isDuration ? parseDuration(s)?.toDouble() : num.tryParse(s.trim());
        final num? a = _needsValue ? parse(_v1.text) : 0;
        final num? b = _needsSecond ? parse(_v2.text) : null;
        if (a == null || (_needsSecond && b == null)) {
          error = isDuration
              ? l.browseEditorInvalidDuration
              : l.browseEditorInvalidNumber;
        } else {
          out = NumberCriterion(
            id: id,
            isFloat: _spec.kind == CriterionKind.float,
            modifier: m!,
            value: a,
            value2: b,
          );
        }
      case CriterionEditorType.rating:
        if (_needsValue && (_stars1 == 0 || (_needsSecond && _stars2 == 0))) {
          error = l.browseEditorEmptyValue;
        } else {
          out = NumberCriterion(
            id: id,
            isFloat: false,
            modifier: m!,
            value: _stars1 * 20,
            value2: _needsSecond ? _stars2 * 20 : null,
          );
        }
      case CriterionEditorType.date:
        final String a = _v1.text.trim();
        final String b = _v2.text.trim();
        if (_needsValue &&
            (!isValidDate(a) || (_needsSecond && !isValidDate(b)))) {
          error = l.browseEditorInvalidDate;
        } else {
          out = DateCriterion(
            id: id,
            isTimestamp: _spec.kind == CriterionKind.timestamp,
            modifier: m!,
            value: _needsValue ? a : null,
            value2: _needsSecond ? b : null,
          );
        }
      case CriterionEditorType.boolean:
        out = BooleanCriterion(id: id, value: _bool);
      case CriterionEditorType.flag:
        out = StringValueCriterion(id: id, value: _bool ? 'true' : 'false');
      case CriterionEditorType.ids:
        if (_needsValue && _ids.isEmpty) {
          error = l.browseEditorPickRequired;
        } else {
          out = IdsCriterion(
            id: id,
            hierarchical: _spec.hasDepth,
            modifier: m!,
            items: _needsValue ? List<IdLabel>.of(_ids) : null,
            depth: _spec.hasDepth ? (_subItems ? -1 : 0) : null,
            targetEntity: _spec.targetEntity,
          );
        }
      case CriterionEditorType.resolution:
        final String? r = _resolution;
        if (r == null) {
          error = l.browseEditorPickRequired;
        } else {
          out = ResolutionCriterion(
            id: id,
            modifier: m!,
            label: resolutionChoices
                .firstWhere(((String, String) c) => c.$1 == r)
                .$2,
            value: r,
          );
        }
      case CriterionEditorType.gender:
      case CriterionEditorType.orientation:
        final bool gender = _type == CriterionEditorType.gender;
        if (_needsValue && _enumValues.isEmpty) {
          error = l.browseEditorPickRequired;
        } else {
          final List<(String, String)> choices = gender
              ? genderChoices
              : orientationChoices;
          out = EnumListCriterion(
            id: id,
            kind: gender ? CriterionKind.gender : CriterionKind.orientation,
            modifier: gender ? m : null,
            labels: <String>[
              for (final (String wire, String label) in choices)
                if (_needsValue && _enumValues.contains(wire)) label,
            ],
          );
        }
    }
    return (out, error);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<Widget> children = <Widget>[
      if (_modifiers.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: DropdownButtonFormField<CriterionModifier>(
            key: const ValueKey<String>('criterion-modifier'),
            initialValue: _modifier,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.browseEditorModifier),
            items: <DropdownMenuItem<CriterionModifier>>[
              for (final CriterionModifier m in _modifiers)
                DropdownMenuItem<CriterionModifier>(
                  value: m,
                  child: Text(BrowseStrings.modifier(l, m)),
                ),
            ],
            onChanged: (CriterionModifier? m) {
              setState(() {
                _modifier = m;
                _error = null;
              });
              _changed();
            },
          ),
        ),
      if (_needsValue) ..._valueEditor(l),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              key: const ValueKey<String>('criterion-error'),
              style: TextStyle(color: StashPalette.of(context).dangerInk),
            ),
          ),
        ),
      const SizedBox(height: StashTokens.space3),
    ];
    if (_type == CriterionEditorType.ids || _inline) {
      return Column(mainAxisSize: MainAxisSize.min, children: children);
    }
    return SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    String? hint,
    TextInputType? keyboard,
    Key? key,
  }) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: StashTokens.space4,
      vertical: StashTokens.space2,
    ),
    child: TextField(
      key: key,
      controller: c,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label, hintText: hint),
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
        _changed();
      },
    ),
  );

  List<Widget> _valueEditor(AppLocalizations l) {
    final bool two = _needsSecond;
    switch (_type) {
      case CriterionEditorType.text:
        return <Widget>[
          _field(
            _v1,
            l.browseEditorValue,
            key: const ValueKey<String>('criterion-v1'),
          ),
        ];
      case CriterionEditorType.number:
        const TextInputType numeric = TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        );
        return <Widget>[
          _field(
            _v1,
            two ? l.browseEditorFrom : l.browseEditorValue,
            keyboard: numeric,
            key: const ValueKey<String>('criterion-v1'),
          ),
          if (two)
            _field(
              _v2,
              l.browseEditorTo,
              keyboard: numeric,
              key: const ValueKey<String>('criterion-v2'),
            ),
        ];
      case CriterionEditorType.duration:
        return <Widget>[
          _field(
            _v1,
            two ? l.browseEditorFrom : l.browseEditorValue,
            hint: l.browseEditorDurationHint,
            keyboard: TextInputType.datetime,
            key: const ValueKey<String>('criterion-v1'),
          ),
          if (two)
            _field(
              _v2,
              l.browseEditorTo,
              hint: l.browseEditorDurationHint,
              keyboard: TextInputType.datetime,
              key: const ValueKey<String>('criterion-v2'),
            ),
        ];
      case CriterionEditorType.date:
        return <Widget>[
          _field(
            _v1,
            two ? l.browseEditorFrom : l.browseEditorValue,
            hint: l.browseEditorDateHint,
            keyboard: TextInputType.datetime,
            key: const ValueKey<String>('criterion-v1'),
          ),
          if (two)
            _field(
              _v2,
              l.browseEditorTo,
              hint: l.browseEditorDateHint,
              keyboard: TextInputType.datetime,
              key: const ValueKey<String>('criterion-v2'),
            ),
        ];
      case CriterionEditorType.rating:
        Widget stars(int value, ValueChanged<int> set, String label) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(label)),
              RatingStars(
                rating100: value * 20,
                showNumber: false,
                tapAgainClears: true,
                semanticLabel: label,
                valueLabelBuilder: (int r) =>
                    l.browseEditorStars((r / 20).round()),
                size: StashTokens.iconMd,
                onChanged: (int? r) {
                  setState(() {
                    set(((r ?? 0) / 20).round());
                    _error = null;
                  });
                  _changed();
                },
              ),
            ],
          ),
        );
        return <Widget>[
          stars(
            _stars1,
            (int v) => _stars1 = v,
            two ? l.browseEditorFrom : l.browseEditorValue,
          ),
          if (two) stars(_stars2, (int v) => _stars2 = v, l.browseEditorTo),
        ];
      case CriterionEditorType.boolean:
      case CriterionEditorType.flag:
        return <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: _inline
                ? StashSegmented<int>(
                    key: const ValueKey<String>('criterion-tristate'),
                    segments: <StashSegment<int>>[
                      StashSegment<int>(value: 0, label: l.browseFilterAny),
                      StashSegment<int>(value: 1, label: l.browseEditorYes),
                      StashSegment<int>(value: 2, label: l.browseEditorNo),
                    ],
                    selected: _any ? 0 : (_bool ? 1 : 2),
                    onChanged: (int v) {
                      setState(() {
                        _any = v == 0;
                        if (v != 0) _bool = v == 1;
                      });
                      if (v == 0) {
                        widget.onCleared?.call();
                      } else {
                        _changed();
                      }
                    },
                  )
                : StashSegmented<bool>(
                    segments: <StashSegment<bool>>[
                      StashSegment<bool>(value: true, label: l.browseEditorYes),
                      StashSegment<bool>(value: false, label: l.browseEditorNo),
                    ],
                    selected: _bool,
                    onChanged: (bool v) => setState(() => _bool = v),
                  ),
          ),
        ];
      case CriterionEditorType.resolution:
        return <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: Wrap(
              spacing: StashTokens.space2,
              runSpacing: StashTokens.space2,
              children: <Widget>[
                for (final (String wire, String label) in resolutionChoices)
                  StashChip(
                    key: ValueKey<String>('res-$wire'),
                    label: label,
                    selected: _resolution == wire,
                    onSelected: (_) {
                      setState(() {
                        _resolution = wire;
                        _error = null;
                      });
                      _changed();
                    },
                  ),
              ],
            ),
          ),
        ];
      case CriterionEditorType.gender:
      case CriterionEditorType.orientation:
        final bool gender = _type == CriterionEditorType.gender;
        return <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: Wrap(
              spacing: StashTokens.space2,
              runSpacing: StashTokens.space2,
              children: <Widget>[
                for (final (String wire, String _)
                    in gender ? genderChoices : orientationChoices)
                  StashChip(
                    key: ValueKey<String>('enum-$wire'),
                    label: gender
                        ? BrowseStrings.gender(l, wire)
                        : BrowseStrings.orientation(l, wire),
                    selected: _enumValues.contains(wire),
                    onSelected: (bool on) {
                      setState(() {
                        if (on) {
                          _enumValues.add(wire);
                        } else {
                          _enumValues.remove(wire);
                        }
                        _error = null;
                      });
                      _changed();
                    },
                  ),
              ],
            ),
          ),
        ];
      case CriterionEditorType.ids:
        return <Widget>[
          if (_spec.hasDepth)
            SwitchListTile(
              key: const ValueKey<String>('criterion-subitems'),
              title: Text(l.browseEditorSubItems),
              value: _subItems,
              onChanged: (bool v) {
                setState(() => _subItems = v);
                _changed();
              },
            ),
          if (_inline)
            IdPicker(
              target: _spec.targetEntity ?? widget.kind.entity,
              selected: _ids,
              maxListHeight: _inlinePickerListHeight,
              onChanged: () {
                setState(() => _error = null);
                _changed();
              },
            )
          else
            Flexible(
              child: IdPicker(
                target: _spec.targetEntity ?? widget.kind.entity,
                selected: _ids,
                onChanged: () => setState(() => _error = null),
              ),
            ),
        ];
    }
  }
}

/// `h:mm:ss`, `m:ss` or plain seconds → seconds; null when unreadable.
int? parseDuration(String raw) {
  final String s = raw.trim();
  if (s.isEmpty) return null;
  final List<String> parts = s.split(':');
  if (parts.length > 3) return null;
  int total = 0;
  for (final String p in parts) {
    final int? n = int.tryParse(p.trim());
    if (n == null || n < 0) return null;
    total = total * 60 + n;
  }
  return total;
}

/// `YYYY`, `YYYY-MM` or `YYYY-MM-DD` with a real calendar date.
bool isValidDate(String s) {
  final RegExpMatch? m = RegExp(r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?$')
      .firstMatch(s);
  if (m == null) return false;
  final int y = int.parse(m.group(1)!);
  final int mo = int.tryParse(m.group(2) ?? '1') ?? 1;
  final int d = int.tryParse(m.group(3) ?? '1') ?? 1;
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return false;
  final DateTime dt = DateTime(y, mo, d);
  return dt.month == mo && dt.day == d;
}
