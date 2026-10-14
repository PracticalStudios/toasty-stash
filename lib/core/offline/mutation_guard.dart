import '../result.dart';
import 'connectivity.dart';

/// Runs writes through connectivity tracking (D12/O10, D57.7–8). A write
/// the user started is always sent, even while the last read failed: the
/// server may be back before the quiet retry noticed. A failure is
/// returned as is; there is no queue and never a faked success.
class MutationGuard {
  const MutationGuard(this._tracker);

  final ConnectivityTracker _tracker;

  Future<Result<T>> run<T>(Future<Result<T>> Function() mutation) =>
      _tracker.track(mutation);
}
