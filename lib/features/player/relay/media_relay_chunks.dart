part of 'media_relay.dart';

// Chunked-body helpers for the relay's responses (split from
// media_relay.dart to keep it under the 800-line cap).

final Uint8List _crlf = Uint8List.fromList(<int>[13, 10]);
final Uint8List _lastChunk = Uint8List.fromList(<int>[48, 13, 10, 13, 10]);

/// Splits [src] into pieces of at most [size] bytes. Small reads are passed
/// on at once (a live transcode is never held back to fill a piece); large
/// reads are cut so no piece exceeds [size]. Pausing the result pauses
/// [src].
Stream<List<int>> fixedChunks(Stream<List<int>> src, int size) async* {
  await for (final List<int> data in src) {
    if (data.length <= size) {
      yield data;
      continue;
    }
    for (int off = 0; off < data.length; off += size) {
      final int end = min(off + size, data.length);
      yield data is Uint8List
          ? Uint8List.sublistView(data, off, end)
          : data.sublist(off, end);
    }
  }
}
