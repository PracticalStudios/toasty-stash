/// Device-local first-paint cache (spec §11.3,
/// `AO:src/features/algorithm/instantCache.ts`). Storage is injected so the
/// engine does no I/O itself.
library;

import 'dart:convert';

import 'feed_constants.dart';
import 'feed_math.dart';
import 'feed_models.dart';
import 'feed_save_policy.dart';

/// Minimal string key-value storage.
abstract interface class FeedKeyValueStore {
  String? getString(String key);
  void setString(String key, String value);
  void remove(String key);
}

/// [FeedKeyValueStore] kept in memory.
final class InMemoryFeedKeyValueStore implements FeedKeyValueStore {
  final Map<String, String> values = {};

  @override
  String? getString(String key) => values[key];

  @override
  void setString(String key, String value) => values[key] = value;

  @override
  void remove(String key) => values.remove(key);
}

/// A stored instant-cache record.
final class InstantCacheRecord {
  const InstantCacheRecord({
    required this.pages,
    required this.signature,
    required this.savedAt,
    this.stateVersion,
  });

  final List<List<FeedPost>> pages;
  final String signature;

  /// Epoch ms when written.
  final int savedAt;
  final int? stateVersion;

  Map<String, Object?> toJson() => {
        'pages': [
          for (final pg in pages) [for (final p in pg) p.toJson()],
        ],
        'signature': signature,
        'savedAt': savedAt,
        'stateVersion': stateVersion,
      };
}

/// Read/write/clear rules for the instant cache.
final class FeedInstantCache {
  const FeedInstantCache(this._store, this._clock);

  final FeedKeyValueStore _store;
  final FeedClock _clock;

  /// Store [pages] as light posts with [signature]; failures are ignored.
  void write(List<List<FeedPost>> pages, String signature) {
    try {
      final record = InstantCacheRecord(
        pages: [
          for (final pg in pages) [for (final p in pg) p.light()],
        ],
        signature: signature,
        savedAt: _clock.nowMs(),
        stateVersion: FeedConstants.stateVersion,
      );
      _store.setString(FeedConstants.instantCacheKey, jsJsonEncode(record.toJson()));
    } on Object {
      // Instant paint simply will not happen.
    }
  }

  /// The record when it has pages, a string signature, state version 3, an
  /// age of 0..7 days, and a signature whose first three entries equal
  /// [sort], [filterMode] and [search]; else null.
  InstantCacheRecord? read(String sort, String filterMode, String? search) {
    try {
      final raw = _store.getString(FeedConstants.instantCacheKey);
      if (raw == null || raw.isEmpty) return null;
      final rec = jsonDecode(raw);
      if (rec is! Map) return null;
      final pages = rec['pages'];
      if (pages is! List || pages.isEmpty) return null;
      final signature = rec['signature'];
      if (signature is! String) return null;
      if (rec['stateVersion'] != FeedConstants.stateVersion) return null;
      final savedAt = jsonInt(rec['savedAt']) ?? 0;
      final age = _clock.nowMs() - savedAt;
      if (age < 0 || age > FeedConstants.instantCacheMaxAgeMs) return null;
      final sig = jsonDecode(signature);
      if (sig is! List || sig.length < 3) return null;
      if (sig[0] != sort || sig[1] != filterMode || sig[2] != (search ?? '')) {
        return null;
      }
      return InstantCacheRecord(
        pages: [
          for (final pg in pages)
            [for (final p in pg as List) FeedPost.fromJson(p)],
        ],
        signature: signature,
        savedAt: savedAt,
        stateVersion: FeedConstants.stateVersion,
      );
    } on Object {
      return null;
    }
  }

  /// Remove the record.
  void clear() {
    try {
      _store.remove(FeedConstants.instantCacheKey);
    } on Object {
      // Ignored, as in the add-on.
    }
  }
}
