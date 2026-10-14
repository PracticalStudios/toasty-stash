import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Keys above the keyboard (D51.1): `.`, `:`, `:9999`, the phone's own
/// network prefix (`192.168.1.`) and Paste. They never take focus, so the
/// keyboard stays up; each is at least 48 × 48 dp.
class QuickKeys extends StatelessWidget {
  const QuickKeys({
    super.key,
    required this.onInsert,
    this.prefix,
    this.onPaste,
  });

  final ValueChanged<String> onInsert;

  /// The phone's /24 prefix, or null when unknown.
  final String? prefix;
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return TextFieldTapRegion(
      child: Container(
        key: const ValueKey<String>('landing-quick-keys'),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border(top: BorderSide(color: p.outlineVariant)),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space2,
          vertical: StashTokens.space1,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _Key(
                text: '.',
                semantic: l.landingKeyDotSemantic,
                onTap: () => onInsert('.'),
              ),
              _Key(
                text: ':',
                semantic: l.landingKeyColonSemantic,
                onTap: () => onInsert(':'),
              ),
              _Key(
                text: ':9999',
                semantic: l.landingKeyPortSemantic,
                onTap: () => onInsert(':9999'),
              ),
              if (prefix != null)
                _Key(
                  text: prefix!,
                  semantic: l.landingKeyPrefixSemantic(prefix!),
                  onTap: () => onInsert(prefix!),
                ),
              if (onPaste != null)
                _Key(
                  icon: Icons.content_paste_rounded,
                  semantic: l.landingPaste,
                  onTap: onPaste!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.semantic,
    required this.onTap,
    this.text,
    this.icon,
  });

  final String? text;
  final IconData? icon;
  final String semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StashTokens.space1 / 2),
      child: Semantics(
        container: true,
        button: true,
        label: semantic,
        excludeSemantics: true,
        child: Material(
          color: p.raised,
          borderRadius: BorderRadius.circular(StashTokens.space2),
          child: InkWell(
            canRequestFocus: false,
            borderRadius: BorderRadius.circular(StashTokens.space2),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StashTokens.space3,
                ),
                child: Center(
                  widthFactor: 1,
                  child: icon != null
                      ? Icon(
                          icon,
                          size: StashTokens.iconSm,
                          color: p.textPrimary,
                        )
                      : Text(
                          text!,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Paste chip in the empty address field (40 dp drawn, 48 dp target).
class PasteChip extends StatelessWidget {
  const PasteChip({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: StashTokens.space1),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Material(
            color: p.raised,
            shape: const StadiumBorder(),
            child: InkWell(
              key: const ValueKey<String>('landing-paste'),
              customBorder: const StadiumBorder(),
              canRequestFocus: false,
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StashTokens.space3,
                  vertical: StashTokens.space2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.content_paste_rounded,
                      size: StashTokens.iconXs,
                      color: p.textPrimary,
                    ),
                    const SizedBox(width: StashTokens.space1),
                    Text(
                      l.landingPaste,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
