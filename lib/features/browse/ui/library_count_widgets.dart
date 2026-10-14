import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/theme/tokens.dart';
import '../data/browse_source.dart';
import '../state/library_counts.dart';

/// A library number that changes in place (D182 Q2 A): the old text fades
/// into the new one over [StashTokens.durPaneFade]. [text] is what decides a
/// change; [child] draws it. While both show, the box is as wide as the
/// wider one, so nothing next to it jumps mid-fade (D172). A server switch
/// is never a fade: the switcher is keyed by the book's server, so the old
/// server's text is dropped on the first frame (A10).
class CountFade extends StatefulWidget {
  const CountFade({
    super.key,
    required this.text,
    required this.child,
    this.alignment = Alignment.center,
  });

  final String text;
  final Widget child;

  /// Where the old and new text sit against each other mid-fade.
  final AlignmentGeometry alignment;

  @override
  State<CountFade> createState() => _CountFadeState();
}

class _CountFadeState extends State<CountFade> {
  /// Whether a ProviderScope is above (a bare widget test has none, so no
  /// server). Looked up once: a widget's ancestors never change.
  bool? _hasScope;

  @override
  Widget build(BuildContext context) {
    _hasScope ??=
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;
    if (!_hasScope!) return _switcher('');
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? _) => _switcher(
        ref.watch(libraryCountsProvider.select((LibraryBook b) => b.serverId)),
      ),
    );
  }

  Widget _switcher(String server) => AnimatedSwitcher(
    key: ValueKey<String>('count-fade-server-$server'),
    duration: StashTokens.durPaneFade,
    layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
      alignment: widget.alignment,
      children: <Widget>[...previous, ?current],
    ),
    child: KeyedSubtree(
      key: ValueKey<String>(widget.text),
      child: widget.child,
    ),
  );
}

/// A screen that shows library numbers: when it opens, the library book is
/// refreshed in the background if its last pass is older than 60 s.
class LibraryCountsVisit extends ConsumerStatefulWidget {
  const LibraryCountsVisit({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LibraryCountsVisit> createState() => _LibraryCountsVisitState();
}

class _LibraryCountsVisitState extends ConsumerState<LibraryCountsVisit> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(libraryCountsProvider.notifier).refreshIfStale();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// App-wide triggers of the library book's background pass: a session
/// opening (also after a server switch) and the server coming back when the
/// book is older than 60 s. Never a timer.
class LibraryCountsTriggers extends ConsumerStatefulWidget {
  const LibraryCountsTriggers({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LibraryCountsTriggers> createState() =>
      _LibraryCountsTriggersState();
}

class _LibraryCountsTriggersState extends ConsumerState<LibraryCountsTriggers> {
  @override
  void initState() {
    super.initState();
    ref.listenManual<BrowseSource?>(browseSourceProvider, (
      BrowseSource? before,
      BrowseSource? now,
    ) {
      if (now == null || identical(before, now)) return;
      ref.read(libraryCountsProvider.notifier).refresh();
    }, fireImmediately: true);
    ref.listenManual<int>(serverBackCountProvider, (_, _) {
      ref.read(libraryCountsProvider.notifier).refreshIfStale();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
