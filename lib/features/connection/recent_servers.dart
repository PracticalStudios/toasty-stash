import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging.dart';
import '../../data/connection/server_address.dart';
import '../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;

/// One remembered add-server entry (owner finding O-F4): the normalized
/// address and the optional name. Never holds an API key, username or
/// password; the address is the normalized form, which cannot carry user
/// info, a query or a fragment.
class RecentServer {
  const RecentServer({required this.address, this.name = ''});

  /// Normalized display address (for example `http://192.168.1.5:9999`).
  final String address;
  final String name;

  /// De-duplication key: the normalized canonical address.
  String get key => ServerAddress.tryParse(address)?.canonical ?? address;

  Map<String, String> toJson() => <String, String>{
    'address': address,
    'name': name,
  };

  static RecentServer? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? a = json['address'];
    final Object? n = json['name'];
    if (a is! String) return null;
    final ServerAddress? parsed = ServerAddress.tryParse(a);
    if (parsed == null) return null;
    return RecentServer(address: parsed.display, name: n is String ? n : '');
  }

  @override
  bool operator ==(Object other) =>
      other is RecentServer && other.address == address && other.name == name;

  @override
  int get hashCode => Object.hash(address, name);

  @override
  String toString() => 'RecentServer($address)';
}

/// Recent add-server entries, newest first, at most [maxEntries], stored in
/// shared preferences under [storageKey] (never the secure store).
///
/// Memory O(10) entries; every operation O(10) plus one small write.
class RecentServersController extends Notifier<List<RecentServer>> {
  static const String storageKey = 'champ.connection.recent.v1';
  static const int maxEntries = 10;

  Future<void>? _loading;

  @override
  List<RecentServer> build() {
    _loading = _load();
    return const <RecentServer>[];
  }

  /// Completes when the stored entries have been read.
  Future<void> get ready => _loading ?? Future<void>.value();

  Future<SharedPreferences> _prefs() =>
      ref.read(appPreferencesStorageProvider)();

  Future<void> _load() async {
    try {
      final String? raw = (await _prefs()).getString(storageKey);
      if (raw == null || !ref.mounted) return;
      final Object? json = jsonDecode(raw);
      if (json is! List) return;
      final List<RecentServer> read = <RecentServer>[];
      for (final Object? e in json) {
        final RecentServer? r = RecentServer.fromJson(e);
        if (r != null && !read.any((RecentServer x) => x.key == r.key)) {
          read.add(r);
        }
      }
      // Anything recorded before the stored list finished loading wins.
      state = _merge(state, read);
    } catch (e) {
      logger.warn('Recent servers could not be read: $e');
    }
  }

  static List<RecentServer> _merge(
    List<RecentServer> newer,
    List<RecentServer> older,
  ) {
    final List<RecentServer> out = <RecentServer>[...newer];
    for (final RecentServer r in older) {
      if (!out.any((RecentServer x) => x.key == r.key)) out.add(r);
    }
    return out.take(maxEntries).toList(growable: false);
  }

  /// Remembers [address] with [name] as the newest entry. An empty [name]
  /// keeps the name already remembered for the same address.
  Future<void> record(ServerAddress address, String name) async {
    await ready;
    final String trimmed = name.trim();
    final String key = address.canonical;
    final RecentServer? old = state
        .where((RecentServer r) => r.key == key)
        .firstOrNull;
    final RecentServer entry = RecentServer(
      address: address.display,
      name: trimmed.isEmpty ? (old?.name ?? '') : trimmed,
    );
    state = _merge(<RecentServer>[entry], state);
    await _persist();
  }

  /// Forgets [entry].
  Future<void> remove(RecentServer entry) async {
    await ready;
    state = <RecentServer>[
      for (final RecentServer r in state)
        if (r.key != entry.key) r,
    ];
    await _persist();
  }

  Future<void> _persist() async {
    try {
      await (await _prefs()).setString(
        storageKey,
        jsonEncode(<Map<String, String>>[
          for (final RecentServer r in state) r.toJson(),
        ]),
      );
    } catch (e) {
      logger.warn('Recent servers could not be stored: $e');
    }
  }
}

final NotifierProvider<RecentServersController, List<RecentServer>>
recentServersProvider =
    NotifierProvider<RecentServersController, List<RecentServer>>(
      RecentServersController.new,
    );
