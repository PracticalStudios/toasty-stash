import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Gives [child] a screen-reader text that differs from what it shows
/// (D240): a size shown as "1920 × 1080" is spoken "1920 by 1080", a range
/// shown with an en dash is spoken with "to". Only the wrapped text is
/// replaced; the look is unchanged.
class Spoken extends StatelessWidget {
  const Spoken({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(label: label, excludeSemantics: true, child: child);
}

/// Spoken forms of the symbols that stay on screen (D240 Q3 B, Q5 B).
abstract final class SpokenForms {
  /// "1920 by 1080" for "1920 × 1080".
  static String dimensions(AppLocalizations l, Object width, Object height) =>
      l.spokenDimensions('$width', '$height');

  /// "1.5 times" for "1.5×".
  static String times(AppLocalizations l, String value) => l.spokenTimes(value);

  /// "2024 to 2026" for "2024 – 2026".
  static String range(AppLocalizations l, String from, String to) =>
      l.spokenRange(from, to);
}
