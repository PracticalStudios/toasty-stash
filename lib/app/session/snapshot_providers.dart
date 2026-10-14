import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/local/json_snapshot_store.dart';

/// Where the last Home page and the favorite ids are kept between starts.
/// The app overrides this with [appJsonSnapshotStore] (on disk, see
/// `main.dart`); the default keeps them in memory only, so a widget test
/// never waits on a platform folder and starts with nothing saved.
final Provider<JsonSnapshotStore> jsonSnapshotStoreProvider =
    Provider<JsonSnapshotStore>((Ref ref) => MemoryJsonSnapshotStore());

/// The on-disk store in the app support folder's `snapshots/`.
JsonSnapshotStore appJsonSnapshotStore() => FileJsonSnapshotStore(
  () async => Directory(
    '${(await getApplicationSupportDirectory()).path}'
    '${Platform.pathSeparator}snapshots',
  ),
);
