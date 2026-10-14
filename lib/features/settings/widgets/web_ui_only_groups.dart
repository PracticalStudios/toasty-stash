import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart' show StashMotion;
import '../state/settings_providers.dart';

/// Web interface settings only the Stash web UI reads, folded under one
/// "Web UI only" row (D50.8): nothing is removed, and a search jump to
/// one of them opens the fold first.
class WebUiOnlyGroups extends ConsumerStatefulWidget {
  const WebUiOnlyGroups({
    super.key,
    required this.fieldIds,
    required this.children,
    this.forceOpen = false,
  });

  /// Setting ids inside (a jump to one opens the fold).
  final Set<String> fieldIds;
  final List<Widget> children;

  /// Kept open (a field inside has an error to show).
  final bool forceOpen;

  static const Key toggleKey = ValueKey<String>('settings-web-ui-only-toggle');

  /// The revealing wrapper around the rows (present while open or moving).
  static const Key rowsKey = ValueKey<String>('settings-web-ui-only-rows');

  @override
  ConsumerState<WebUiOnlyGroups> createState() => _WebUiOnlyGroupsState();
}

class _WebUiOnlyGroupsState extends ConsumerState<WebUiOnlyGroups>
    with SingleTickerProviderStateMixin {
  late bool _open = widget.fieldIds.contains(ref.read(settingJumpProvider));

  /// 0 = rows folded, 1 = open (D91 P4): 340 ms on the sheet curve when
  /// opening, 200 ms on the exit curve when closing (the flipped exit
  /// curve, so the close reads as the page's `1 - out(t)`).
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: (_open || widget.forceOpen) ? 1 : 0,
  );
  late final Animation<double> _factor = CurvedAnimation(
    parent: _c,
    curve: StashTokens.easeSheet,
    reverseCurve: StashTokens.easeOut.flipped,
  );

  bool get _isOpen => _open || widget.forceOpen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _c.duration = StashMotion.of(context, StashTokens.durAccordionOpen);
    _c.reverseDuration = StashMotion.of(context, StashTokens.durAccordionClose);
  }

  @override
  void didUpdateWidget(WebUiOnlyGroups old) {
    super.didUpdateWidget(old);
    if (old.forceOpen != widget.forceOpen) {
      // Runs during build; start the motion after the frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sync();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _sync() {
    if (_isOpen) {
      if (!_c.isForwardOrCompleted) _c.forward();
    } else if (_c.isForwardOrCompleted) {
      _c.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(settingJumpProvider, (_, String? next) {
      if (!_open && widget.fieldIds.contains(next)) {
        setState(() => _open = true);
        _sync();
      }
    });
    final AppLocalizations l = AppLocalizations.of(context);
    final bool open = _open || widget.forceOpen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: StashTokens.space4),
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              expanded: open,
              child: ListTile(
                key: WebUiOnlyGroups.toggleKey,
                title: Text(l.settingsWebUiOnlyTitle),
                subtitle: Text(
                  l.settingsWebUiOnlyDesc,
                  style: TextStyle(color: StashPalette.of(context).textMuted),
                ),
                trailing: AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: StashMotion.of(context, StashTokens.durChevron),
                  curve: StashTokens.easeSheet,
                  child: const Icon(Icons.expand_more_rounded),
                ),
                onTap: widget.forceOpen
                    ? null
                    : () {
                        setState(() => _open = !_open);
                        _sync();
                      },
              ),
            ),
          ),
        ),
        // The rows are laid out at full height and revealed from the top
        // by a clip; nothing is built while folded.
        AnimatedBuilder(
          animation: _c,
          builder: (BuildContext context, Widget? _) => _c.isDismissed
              ? const SizedBox.shrink()
              : SizeTransition(
                  key: WebUiOnlyGroups.rowsKey,
                  sizeFactor: _factor,
                  alignment: AlignmentDirectional.topStart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.children,
                  ),
                ),
        ),
      ],
    );
  }
}
