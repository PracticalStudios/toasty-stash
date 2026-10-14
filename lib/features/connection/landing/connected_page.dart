import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../setup/setup_step_page.dart' show SetupInlineProblem;
import 'landing_parts.dart';

/// How long the Connected screen stays before Home (D51.1: about 1 s).
const Duration kConnectedPause = Duration(seconds: 1);

/// "Connected" (D51.1, replaces the Name step on the main path): the
/// check mark, the version and address, the name (the host by default)
/// with Rename, and "Opening your library…" for about a second, then
/// [onDone] saves the server and opens Home. Rename stops the wait; Done
/// then saves. No "Change sign-in" link here (D57.10: sign-in is changed
/// in Settings). A failed save shows its message and
/// Done again.
class ConnectedPage extends StatefulWidget {
  const ConnectedPage({
    super.key,
    required this.name,
    required this.nameFocus,
    required this.address,
    required this.version,
    required this.onDone,
    this.saving = false,
    this.problem,
    this.warning,
    this.pause = kConnectedPause,
  });

  /// Connected, but something needs a look first (D115: the proxy blocks
  /// thumbnails): shown, and Home waits for Done.
  final String? warning;

  final TextEditingController name;
  final FocusNode nameFocus;
  final String address;
  final String version;
  final VoidCallback onDone;
  final bool saving;
  final String? problem;
  final Duration pause;

  @override
  State<ConnectedPage> createState() => _ConnectedPageState();
}

class _ConnectedPageState extends State<ConnectedPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: widget.pause,
  )..addStatusListener(_onWait);

  /// The user took over (Rename): no automatic Home.
  bool _held = false;

  @override
  void initState() {
    super.initState();
    widget.name.addListener(_refresh);
    _wait.forward();
  }

  @override
  void dispose() {
    widget.name.removeListener(_refresh);
    _wait.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _onWait(AnimationStatus s) {
    if (s == AnimationStatus.completed &&
        !_held &&
        widget.warning == null &&
        mounted) {
      widget.onDone();
    }
  }

  void _hold() {
    if (_held) return;
    _wait.stop();
    setState(() => _held = true);
  }

  void _rename() {
    _hold();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.nameFocus.requestFocus();
      widget.name.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.name.text.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String name = widget.name.text.trim().isEmpty
        ? widget.address
        : widget.name.text.trim();
    final bool showDone =
        _held || widget.problem != null || widget.warning != null;
    return ListView(
      key: const ValueKey<String>('setup-connected'),
      padding: const EdgeInsets.all(StashTokens.space5),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: <Widget>[
                const SizedBox(height: StashTokens.space6),
                ExcludeSemantics(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: p.action,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 40,
                      color: p.onAction,
                    ),
                  ),
                ),
                const SizedBox(height: StashTokens.space4),
                Semantics(
                  container: true,
                  header: true,
                  liveRegion: true,
                  child: Text(
                    l.landingConnectedTitle,
                    style: text.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: StashTokens.space2),
                Text(
                  l.landingConnectedBody(widget.version, widget.address),
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: StashTokens.space5),
                _NameCard(
                  name: name,
                  editing: _held,
                  controller: widget.name,
                  focusNode: widget.nameFocus,
                  onRename: _rename,
                  onSubmitted: widget.onDone,
                ),
                if (widget.warning != null)
                  Padding(
                    padding: const EdgeInsets.only(top: StashTokens.space4),
                    child: Row(
                      key: const ValueKey<String>('proxy-reach-warning'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(Icons.shield_outlined, color: p.textPrimary),
                        const SizedBox(width: StashTokens.space3),
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              widget.warning!,
                              style: text.bodyMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.problem != null)
                  SetupInlineProblem(text: widget.problem!),
                const SizedBox(height: StashTokens.space5),
                if (showDone)
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: StashTokens.space3,
                    runSpacing: StashTokens.space2,
                    children: <Widget>[
                      StashButton(
                        key: const ValueKey<String>('setup-done'),
                        label: l.setupDone,
                        variant: StashButtonVariant.filled,
                        loading: widget.saving,
                        onPressed: widget.saving ? null : widget.onDone,
                      ),
                    ],
                  )
                else ...<Widget>[
                  AnimatedBuilder(
                    animation: _wait,
                    builder: (BuildContext _, Widget? _) => ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        value: _wait.value,
                        backgroundColor: p.raised,
                      ),
                    ),
                  ),
                  const SizedBox(height: StashTokens.space2),
                  Text(
                    l.landingOpening,
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NameCard extends StatelessWidget {
  const _NameCard({
    required this.name,
    required this.editing,
    required this.controller,
    required this.focusNode,
    required this.onRename,
    required this.onSubmitted,
  });

  final String name;
  final bool editing;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onRename;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space2,
        StashTokens.space3,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(StashTokens.space3),
      ),
      child: Row(
        children: <Widget>[
          InitialCircle(name: name, active: true),
          const SizedBox(width: StashTokens.space4),
          Expanded(
            child: editing
                ? TextField(
                    key: const ValueKey<String>('connection-name'),
                    controller: controller,
                    focusNode: focusNode,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onSubmitted(),
                    decoration: InputDecoration(labelText: l.setupNameLabel),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l.landingConnectedName,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                      Text(
                        name,
                        style: text.bodyLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
          ),
          if (!editing)
            TextButton.icon(
              key: const ValueKey<String>('landing-rename'),
              onPressed: onRename,
              icon: const Icon(Icons.edit_outlined, size: StashTokens.iconSm),
              label: Semantics(
                label: l.landingRenameSemantic(name),
                excludeSemantics: true,
                child: Text(l.landingRename),
              ),
            ),
        ],
      ),
    );
  }
}
