import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/connection/address_cleaner.dart';
import '../../../data/connection/local_network.dart';
import '../../../data/connection/network_scanner.dart';
import '../../../data/connection/server_probe.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../recent_servers.dart';
import '../setup/address_step.dart' show RecentSuggestionsCard;
import '../setup/proxy_section.dart' show showProxyHow;
import '../setup/setup_state.dart';
import 'landing_parts.dart';
import 'landing_services.dart';
import 'live_check.dart';
import 'more_options_window.dart';
import 'quick_keys.dart';
import 'scan_panel.dart';
import 'status_line.dart';

/// Width from which the connect screen uses two columns (tablet
/// landscape, landing round 2 "tablet").
const double kLandingTwoColumnWidth = 840;

/// The connect screen, variant A "One field, live answer" (D51.1), made
/// minimal by D157 Q1 A: logo, title, one address field with one muted
/// helper line (or the live answer), the first-run scan as one "Looking on
/// your Wi-Fi…" line plus found-server cards, one "More options" row
/// (Find Stash on my network, Where do I find the address?, Advanced) and
/// the pinned Connect. Paste chip, quick keys and recent addresses stay.
/// Connect hands the live check's winner (if any) to the setup controller
/// and, while adding, the check runs on this page (Q3 Y: [connecting]).
class ConnectAddressPage extends ConsumerStatefulWidget {
  const ConnectAddressPage({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.suggestions,
    required this.onEdited,
    required this.onPick,
    required this.onRemove,
    required this.onConnect,
    this.problem,
    this.onUseHttps,
    this.editing = false,
    this.firstRun = false,
    this.keyboardOpen = false,
    this.connecting = false,
    this.connectingAddress,
    this.advancedBuilder,
    this.forceOpenAdvanced = false,
    this.onAdvancedOpened,
    this.addressesBuilder,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Remembered addresses to list under the field (empty = none shown).
  final List<RecentServer> suggestions;

  /// The user changed the address (typed, pasted, a key or a fix).
  final VoidCallback onEdited;
  final ValueChanged<RecentServer> onPick;
  final ValueChanged<RecentServer> onRemove;

  /// Connect, with the live check's winner for the current text if any.
  final ValueChanged<ProbeFound?> onConnect;

  /// What the last Connect reported; shown instead of the live answer
  /// until the address changes.
  final SetupProblem? problem;
  final VoidCallback? onUseHttps;

  /// Editing a saved server: no first-run intro.
  final bool editing;

  /// No saved server yet (D246 Q1 A): the only place the proxy hint shows.
  final bool firstRun;

  /// The on-screen keyboard is up (read above the Scaffold, which hides
  /// the inset from its body): quick keys and the compact header.
  final bool keyboardOpen;

  /// The Connect check is running (D157 Q3 Y, adding only): the field
  /// dims, the answer line reads "Connecting to [connectingAddress]…" and
  /// Connect shows its busy state. Back cancels (the setup controller).
  final bool connecting;
  final String? connectingAddress;

  /// The Advanced (reverse proxy, D115) section, built by its owner. When
  /// given, More options gets an "Advanced" row; picking it opens this
  /// section on the page under the More options row for the rest of the
  /// visit. Null (main has no proxy section yet): no Advanced row.
  final WidgetBuilder? advancedBuilder;

  /// A proxy problem opens the Advanced section by itself.
  final bool forceOpenAdvanced;

  /// The Advanced door was used (the section is now on the page).
  final VoidCallback? onAdvancedOpened;

  /// The server's addresses list (multi-address, editing only), built by its
  /// owner; shown under the field while the keyboard is down.
  final WidgetBuilder? addressesBuilder;

  @override
  ConsumerState<ConnectAddressPage> createState() => _ConnectAddressPageState();
}

class _ConnectAddressPageState extends ConsumerState<ConnectAddressPage> {
  late final LandingServices _services = ref.read(landingServicesProvider);
  late final LiveAddressCheck _live = LiveAddressCheck(
    probe: _services.probe,
    network: _services.network,
  );

  /// The user has touched the address: from then on every change runs the
  /// live check (a prefilled address alone doesn't).
  bool _armed = false;
  bool _canPaste = false;
  String _seen = '';
  bool _advancedOpen = false;
  String? _scanNote;

  @override
  void initState() {
    super.initState();
    _advancedOpen = widget.forceOpenAdvanced;
    _seen = widget.controller.text;
    widget.controller.addListener(_onText);
    widget.focusNode.addListener(_onFocus);
    _live.addListener(_onLive);
    if (_seen.isNotEmpty) _live.preview(_seen);
    unawaited(_checkClipboard());
  }

  @override
  void didUpdateWidget(covariant ConnectAddressPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forceOpenAdvanced && !_advancedOpen) {
      _advancedOpen = true;
      // A problem opened the section: bring it into view.
      _showAdvanced();
    }
    if (widget.connecting && !oldWidget.connecting) _live.stop();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    widget.focusNode.removeListener(_onFocus);
    _live.removeListener(_onLive);
    _live.dispose();
    super.dispose();
  }

  void _onLive() {
    if (mounted) setState(() {});
  }

  void _onFocus() {
    if (widget.focusNode.hasFocus) unawaited(_checkClipboard());
    if (mounted) setState(() {});
  }

  void _onText() {
    final String t = widget.controller.text;
    if (t == _seen) return;
    _seen = t;
    if (!_armed) {
      // A prefilled address: describe it, send nothing until touched.
      _live.preview(t);
      return;
    }
    if (widget.problem != null) widget.onEdited();
    _live.edit(t);
    if (mounted) setState(() {});
  }

  void _arm() {
    if (_armed) return;
    _armed = true;
    _seen = '';
  }

  /// Paste chip visible only when the clipboard has text (no Android
  /// paste toast: only `hasStrings` is asked until the user taps).
  Future<void> _checkClipboard() async {
    bool has = false;
    try {
      has = await Clipboard.hasStrings();
    } catch (_) {
      has = false;
    }
    if (mounted && has != _canPaste) setState(() => _canPaste = has);
  }

  void _setText(String text) {
    _arm();
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onEdited();
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String text = (data?.text ?? '').trim();
    if (!mounted) return;
    if (text.isEmpty || cleanAddress(text) is! CleanAccepted) {
      showStashToast(
        context,
        message: AppLocalizations.of(context).landingPasteNothing,
      );
      return;
    }
    _setText(text);
  }

  void _insert(String s) {
    _arm();
    final TextEditingValue v = widget.controller.value;
    final TextSelection sel = v.selection.isValid
        ? v.selection
        : TextSelection.collapsed(offset: v.text.length);
    final String text = v.text.replaceRange(sel.start, sel.end, s);
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: sel.start + s.length),
    );
    widget.onEdited();
  }

  void _connect() {
    if (widget.connecting) return;
    _live.stop();
    widget.onConnect(_live.found?.found);
  }

  void _retry() {
    if (widget.problem != null) {
      widget.onConnect(null);
    } else {
      _live.retry();
    }
  }

  void _tryAddress(String address) {
    _setText(address);
    _live.retry();
  }

  void _pickScanHit(ScanHit hit) {
    _setText(hit.address.display);
    _live.stop();
    widget.onConnect(null);
  }

  void _find({BuildContext? anchor}) {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(
      showNetworkScan(
        context,
        services: _services,
        net: _live.net,
        onPick: _pickScanHit,
        anchor: anchor,
      ),
    );
  }

  /// The More options window hangs from its row; the scan window it
  /// leads to hangs from the same row.
  Future<void> _more() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final LandingMoreAction? action = await showLandingMoreOptions(
      context,
      anchor: _moreKey.currentContext,
      advanced: widget.advancedBuilder != null,
    );
    if (!mounted) return;
    switch (action) {
      case LandingMoreAction.find:
        _find(anchor: _moreKey.currentContext);
      case LandingMoreAction.where:
        unawaited(showWhereToFind(context));
      case LandingMoreAction.advanced:
        widget.onAdvancedOpened?.call();
        setState(() => _advancedOpen = true);
        _showAdvanced();
      case null:
        break;
    }
  }

  void _showAdvanced() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? section = _advancedKey.currentContext;
      if (mounted && section != null) {
        unawaited(Scrollable.ensureVisible(section));
      }
    });
  }

  final GlobalKey _moreKey = GlobalKey();
  final GlobalKey _advancedKey = GlobalKey();

  StatusActions get _actions => StatusActions(
    onRetry: _retry,
    onFind: () => _find(),
    onWhere: () => unawaited(showWhereToFind(context)),
    onTry: _tryAddress,
    onWifi: () => unawaited(_services.network.openWifiSettings()),
    onUseHttps: widget.onUseHttps,
    onProxyHow: () => showProxyHow(context),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool wide =
        MediaQuery.sizeOf(context).width >= kLandingTwoColumnWidth;
    final bool keyboard = widget.keyboardOpen && widget.focusNode.hasFocus;
    final Widget connect = StashButton(
      key: const ValueKey<String>('setup-next'),
      label: widget.connecting ? l.landingConnecting : l.landingConnect,
      // The label itself says "Connecting…" while busy.
      loading: widget.connecting,
      variant: StashButtonVariant.filled,
      expand: !wide,
      // Always enabled: an empty field answers "Enter the server address".
      onPressed: _connect,
    );
    final Widget form = _form(l, wide ? connect : null);
    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(flex: 5, child: _intro(l, keyboard)),
          VerticalDivider(
            width: 1,
            color: StashPalette.of(context).outlineVariant,
          ),
          Expanded(
            flex: 7,
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: StashTokens.space6 * 2,
                vertical: keyboard
                    ? StashTokens.space5
                    : StashTokens.space6 * 2,
              ),
              children: <Widget>[form],
            ),
          ),
        ],
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          StashTokens.space5,
          StashTokens.space5,
          StashTokens.space5,
          StashTokens.space4,
        ),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _phoneHeader(l, keyboard),
                  const SizedBox(height: StashTokens.space5),
                  form,
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: body),
        if (!wide)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space5,
              StashTokens.space2,
              StashTokens.space5,
              StashTokens.space3,
            ),
            child: connect,
          ),
        if (keyboard && !widget.connecting)
          QuickKeys(
            prefix: _live.net.prefix,
            onInsert: _insert,
            onPaste: _canPaste ? () => unawaited(_paste()) : null,
          ),
      ],
    );
  }

  Widget _phoneHeader(AppLocalizations l, bool keyboard) {
    final TextTheme text = Theme.of(context).textTheme;
    final Widget title = Semantics(
      container: true,
      header: true,
      child: Text(
        l.landingTitle,
        style: keyboard ? text.titleLarge : text.headlineSmall,
      ),
    );
    if (keyboard) {
      return Row(
        children: <Widget>[
          const BrandLogo(size: 28),
          const SizedBox(width: StashTokens.space3),
          Expanded(child: title),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const BrandLogo(),
        const SizedBox(height: StashTokens.space3),
        title,
      ],
    );
  }

  Widget _intro(AppLocalizations l, bool keyboard) {
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: StashTokens.space6 + StashTokens.space5,
        vertical: keyboard ? StashTokens.space6 : StashTokens.space6 * 2,
      ),
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BrandLogo(size: keyboard ? 40 : 56),
        ),
        const SizedBox(height: StashTokens.space4),
        Semantics(
          container: true,
          header: true,
          child: Text(l.landingTitle, style: text.headlineMedium),
        ),
        if (!keyboard) ...<Widget>[
          const SizedBox(height: StashTokens.space6),
          const WhereToFindSteps(),
        ],
      ],
    );
  }

  Widget _form(AppLocalizations l, Widget? connect) {
    final SetupProblem? problem = widget.problem;
    final LiveStatus live = _live.status;
    final StatusLineData status = widget.connecting
        ? StatusLineData(
            tone: StatusTone.busy,
            icon: Icons.search_rounded,
            title: l.setupCheckingHelp(
              widget.connectingAddress ?? widget.controller.text,
            ),
          )
        : problem != null
        ? minimalStatusForProblem(l, problem, _actions)
        : minimalStatusForLive(l, live, _actions);
    final bool idle = problem == null && live is LiveHelp && !widget.connecting;
    final String? note = !widget.editing && !kSkipLanScan
        ? _scanNote ??
              (!canScanOn(_live.net) && _live.net.hasTailscale
                  ? l.scanTailscaleHint
                  : !canScanOn(_live.net) &&
                        _live.net.transport != NetworkTransport.unknown
                  ? l.scanNoWifi
                  : null)
        : null;
    final bool empty = widget.controller.text.isEmpty;
    final bool keyboard = widget.keyboardOpen && widget.focusNode.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          hint: l.landingAddressTalkBackHint,
          child: TextField(
            key: const ValueKey<String>('connection-url'),
            enabled: !widget.connecting,
            controller: widget.controller,
            focusNode: widget.focusNode,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.go,
            onTap: _arm,
            onChanged: (_) {
              _arm();
              widget.onEdited();
              _onText();
            },
            onSubmitted: (_) => _connect(),
            style: Theme.of(context).textTheme.titleMedium,
            decoration: InputDecoration(
              labelText: l.landingAddressLabel,
              hintText: l.landingAddressExample,
              suffixIcon: widget.connecting
                  ? null
                  : empty
                  ? (_canPaste
                        ? PasteChip(onPressed: () => unawaited(_paste()))
                        : null)
                  : IconButton(
                      key: const ValueKey<String>('landing-clear'),
                      tooltip: l.landingClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _setText('');
                        widget.focusNode.requestFocus();
                      },
                    ),
            ),
          ),
        ),
        SizedBox(height: idle ? StashTokens.space2 : StashTokens.space4),
        if (idle)
          Semantics(
            key: const ValueKey<String>('landing-status'),
            liveRegion: note != null,
            child: Text(
              note ?? l.landingMinimalHelp,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          )
        else
          StatusLine(
            key: problem != null
                ? const ValueKey<String>('setup-problem')
                : const ValueKey<String>('landing-status'),
            data: status,
          ),
        if (!widget.editing && !kSkipLanScan)
          // Keep the scan alive while typing/checking or showing a problem.
          Visibility(
            visible: empty && problem == null && !widget.connecting,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.only(top: StashTokens.space4),
              child: _FirstRunScan(
                key: const ValueKey<String>('scan-auto'),
                services: _services,
                net: _live.net,
                onPick: _pickScanHit,
                onNote: (String? note) {
                  if (mounted && note != _scanNote) {
                    setState(() => _scanNote = note);
                  }
                },
              ),
            ),
          ),
        if (!widget.connecting &&
            widget.suggestions.isNotEmpty &&
            widget.focusNode.hasFocus)
          RecentSuggestionsCard(
            entries: widget.suggestions,
            onPick: (RecentServer r) {
              _arm();
              widget.onPick(r);
            },
            onRemove: widget.onRemove,
          ),
        if (widget.addressesBuilder != null &&
            !widget.connecting &&
            !keyboard)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space4),
            child: widget.addressesBuilder!(context),
          ),
        // The one door to the less-used functions (D157 Q1 A); hidden
        // while typing (keyboard up) and while connecting, as drawn.
        if (!widget.connecting && !keyboard)
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space2),
            child: LandingLink(
              buttonKey: const ValueKey<String>('landing-more'),
              anchorKey: _moreKey,
              label: l.landingMoreOptions,
              icon: Icons.tune_rounded,
              onPressed: () => unawaited(_more()),
            ),
          ),
        // D246 Q1 A (amends D157 Q1): first run only (no saved server;
        // not on Add server from the server list), one grey line saying
        // where the proxy settings are, until Advanced is on the page.
        if (!widget.connecting &&
            !keyboard &&
            !widget.editing &&
            widget.firstRun &&
            widget.advancedBuilder != null &&
            !(_advancedOpen || widget.forceOpenAdvanced))
          Padding(
            key: const ValueKey<String>('landing-proxy-hint'),
            padding: const EdgeInsetsDirectional.only(
              // Lines up with the More options icon.
              start: StashTokens.space2,
            ),
            child: Text(
              l.landingProxyHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
        if (widget.advancedBuilder != null &&
            (_advancedOpen || widget.forceOpenAdvanced))
          Padding(
            key: _advancedKey,
            padding: const EdgeInsets.only(top: StashTokens.space3),
            child: widget.advancedBuilder!(context),
          ),
        if (connect != null) ...<Widget>[
          const SizedBox(height: StashTokens.space5),
          Align(alignment: AlignmentDirectional.centerEnd, child: connect),
        ],
      ],
    );
  }
}

/// The first-run auto-scan (D85.4 §11 option A): the scan starts by
/// itself on Wi-Fi/Ethernet and servers appear live as tappable cards;
/// a tap fills the address and connects (sign-in only if needed). The
/// manual address field above stays. The scan stops when the page
/// closes ([ScanPanel] cancels on dispose).
class _FirstRunScan extends StatelessWidget {
  const _FirstRunScan({
    super.key,
    required this.services,
    required this.net,
    required this.onPick,
    required this.onNote,
  });

  final ValueChanged<String?> onNote;
  final LandingServices services;
  final LocalNetworkInfo net;
  final ValueChanged<ScanHit> onPick;

  @override
  Widget build(BuildContext context) {
    // Test builds (CHAMP_SKIP_LAN_SCAN): no scan panel at all, so nothing
    // is started or shown; the manual address field above is the page.
    if (kSkipLanScan) return const SizedBox.shrink();
    // The phone's network hasn't been read yet: a spinner, not the
    // no-Wi-Fi line (which would flash on Wi-Fi for one frame).
    if (net.ipv4 == null &&
        net.transport == NetworkTransport.unknown &&
        !net.hasTailscale) {
      return Row(
        children: <Widget>[
          const StashSpinner(size: 16),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            child: Text(
              AppLocalizations.of(context).scanSearching,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ),
        ],
      );
    }
    return ScanPanel(
      services: services,
      net: net,
      onPick: onPick,
      compact: true,
      onNote: onNote,
    );
  }
}
