/// An in-app order of events, for "was this read from the server after that
/// write reached it?". A counter, never a time of day, so no clock of the
/// phone or the server is involved.
library;

int _last = 0;

/// The next stamp: larger than every stamp taken before.
int nextDataStamp() => ++_last;

/// When the request behind an answer went out (only answers that were
/// stamped). O(1); an entry goes with its object.
final Expando<int> dataStamps = Expando<int>('dataStamp');
