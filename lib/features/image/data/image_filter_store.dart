import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/session/session_providers.dart';
import '../../../core/logging.dart';
import '../../../data/connection/server_registry.dart';
import '../../settings/prefs/app_preferences.dart'
    show appPreferencesStorageProvider;
import '../domain/image_color_filter.dart';

/// Saved image color filters on this device, per server (fork
/// `PlaybackEffect` rows keyed by server, id and IMAGE / GALLERY). Stored
/// in shared preferences under the server's prefix, so deleting a server
/// with "wipe local data" removes them too. One small read or write per
/// call.
class ImageFilterStore {
  ImageFilterStore({required this.serverId, required this.preferences});

  final String serverId;
  final Future<SharedPreferences> Function() preferences;

  String _key(String scope, String id) =>
      '${ServerRegistry.serverPrefix(serverId)}imageFilter/$scope/$id';

  Future<ImageColorFilter?> image(String imageId) => _read('image', imageId);

  Future<ImageColorFilter?> gallery(String galleryId) =>
      _read('gallery', galleryId);

  /// Saves [filter] for the image; a neutral filter removes the entry.
  Future<bool> saveImage(String imageId, ImageColorFilter filter) =>
      _write('image', imageId, filter);

  /// Saves [filter] as the default of every image of the gallery.
  Future<bool> saveGallery(String galleryId, ImageColorFilter filter) =>
      _write('gallery', galleryId, filter);

  Future<ImageColorFilter?> _read(String scope, String id) async {
    try {
      final String? raw = (await preferences()).getString(_key(scope, id));
      if (raw == null) return null;
      final ImageColorFilter? f = ImageColorFilter.fromJson(jsonDecode(raw));
      return f != null && f.hasEffect ? f : null;
    } catch (e) {
      logger.warn('Image filter could not be read: $e');
      return null;
    }
  }

  Future<bool> _write(String scope, String id, ImageColorFilter f) async {
    try {
      final SharedPreferences prefs = await preferences();
      if (f.hasEffect) {
        return await prefs.setString(_key(scope, id), jsonEncode(f.toJson()));
      }
      return await prefs.remove(_key(scope, id));
    } catch (e) {
      logger.warn('Image filter could not be saved: $e');
      return false;
    }
  }
}

/// The active server's filter store; null while no server is active.
final Provider<ImageFilterStore?> imageFilterStoreProvider =
    Provider<ImageFilterStore?>((Ref ref) {
      final String? id = ref.watch(activeServerProvider)?.id;
      if (id == null) return null;
      return ImageFilterStore(
        serverId: id,
        preferences: ref.watch(appPreferencesStorageProvider),
      );
    });
