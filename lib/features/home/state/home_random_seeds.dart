import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The newest random seed of each Home row this app run, by the row's
/// provider key (`index|HomeRowSpec.key`). A row's list that is disposed
/// (more than two hidden) and rebuilt starts from this seed, so a chip shows
/// the order it last drew, not the order it first had. A row's spec is not
/// changed: its key is the list's provider key.
final Provider<Map<String, int>> homeRowSeedsProvider =
    Provider<Map<String, int>>((Ref ref) => <String, int>{});
