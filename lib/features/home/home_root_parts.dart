// The Home list states: the centred block, the end of a list and a chip's
// list failure; split out of home_root_screen.dart by job.
part of 'home_root_screen.dart';

/// A state block in the middle of the space left; scrolls when it does
/// not fit (200% text in landscape).
class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Center(child: SingleChildScrollView(child: child));
}

/// The end of a list: the next page's spinner, its retry, or nothing.
class _ListEnd extends StatelessWidget {
  const _ListEnd({
    required this.chipId,
    required this.state,
    required this.onRetry,
  });

  final String chipId;
  final HomeListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D172 Q4 C: the next page's spinner shows only after 0.3 s. D217: the
    // page's cards replace it at once when it lands (no 0.5 s hold here).
    final Widget child = SpinnerGate(
      loading: state.loadingMore && state.moreFailure == null,
      holdMinimum: false,
      spinner: Semantics(label: l.homeLoadingMore, child: const StashSpinner()),
      builder: (BuildContext context) => state.moreFailure == null
          ? const SizedBox.shrink()
          : StateBlock(
              key: ValueKey<String>('home-more-error-$chipId'),
              kind: StateBlockKind.error,
              title: l.homeMoreFailed,
              actionLabel: l.browseRetry,
              onAction: onRetry,
              compact: true,
            ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space4),
      child: Center(child: child),
    );
  }
}

/// A chip's list failed: sign in again, or retry. Unreachable shows the
/// quiet placeholder (D57.7–8); the list reloads when the server answers.
class _HomeListError extends StatelessWidget {
  const _HomeListError({
    required this.failure,
    required this.title,
    required this.onRetry,
  });

  final Failure failure;
  final String title;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (isAuthRecoveryFailure(failure)) {
      return AuthRecoveryBlock(failure: failure);
    }
    if (isConnectivityFailure(failure)) {
      return QuietPlaceholder(
        key: const ValueKey<String>('home-quiet'),
        onRefresh: onRetry,
      );
    }
    return StateBlock(
      key: const ValueKey<String>('home-error'),
      kind: StateBlockKind.error,
      title: title,
      message: l.homeErrorBody,
      actionLabel: l.browseRetry,
      onAction: onRetry,
    );
  }
}
