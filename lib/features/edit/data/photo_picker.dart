import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A picked photo, already scaled down and compressed on the device.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.mimeType});

  final Uint8List bytes;

  /// `image/jpeg` or `image/png`.
  final String mimeType;

  /// The form the server's `image` / `front_image` / `back_image` inputs
  /// take ("a URL or a base64 encoded data URL").
  String toDataUrl() => 'data:$mimeType;base64,${base64Encode(bytes)}';
}

/// Why a pick gave no photo.
enum PhotoPickError {
  /// The photo stays over [PhotoPicker.maxBytes] even after compression.
  tooLarge,

  /// The file could not be read as an image.
  unreadable,

  /// No picker on this platform.
  unavailable,
}

/// A pick that failed ([error]).
class PhotoPickException implements Exception {
  const PhotoPickException(this.error);
  final PhotoPickError error;

  @override
  String toString() => 'PhotoPickException(${error.name})';
}

/// Picks one local image for an entity image (D15). The Android side uses
/// the system photo picker (`MediaStore.ACTION_PICK_IMAGES`, or the
/// document picker before Android 13), so no storage permission is
/// needed. The image is decoded at a reduced size (longest side at most
/// [maxDimension]) and compressed until it is at most [maxBytes], so
/// memory stays O(maxDimension²) whatever the file size; the data URL the
/// upload sends is then at most ~4/3 × [maxBytes].
abstract class PhotoPicker {
  /// Longest side of the uploaded image in pixels.
  static const int maxDimension = 2048;

  /// Largest upload before base64 (bytes).
  static const int maxBytes = 4 * 1024 * 1024;

  /// The picked photo, or null when the user closed the picker. Throws
  /// [PhotoPickException].
  Future<PickedPhoto?> pick();
}

/// [PhotoPicker] over the app's `toasty.stash/photo_picker` channel.
class ChannelPhotoPicker implements PhotoPicker {
  const ChannelPhotoPicker({
    this.channel = const MethodChannel('toasty.stash/photo_picker'),
  });

  final MethodChannel channel;

  @override
  Future<PickedPhoto?> pick() async {
    final Map<Object?, Object?>? r;
    try {
      r = await channel.invokeMapMethod<Object?, Object?>(
        'pickImage',
        <String, Object?>{
          'maxDimension': PhotoPicker.maxDimension,
          'maxBytes': PhotoPicker.maxBytes,
        },
      );
    } on MissingPluginException {
      throw const PhotoPickException(PhotoPickError.unavailable);
    } on PlatformException catch (e) {
      throw PhotoPickException(switch (e.code) {
        'too_large' => PhotoPickError.tooLarge,
        'unavailable' => PhotoPickError.unavailable,
        _ => PhotoPickError.unreadable,
      });
    }
    if (r == null) return null;
    final Object? bytes = r['bytes'];
    final Object? mime = r['mimeType'];
    if (bytes is! Uint8List || bytes.isEmpty) {
      throw const PhotoPickException(PhotoPickError.unreadable);
    }
    if (bytes.length > PhotoPicker.maxBytes) {
      throw const PhotoPickException(PhotoPickError.tooLarge);
    }
    return PickedPhoto(
      bytes: bytes,
      mimeType: mime == 'image/png' ? 'image/png' : 'image/jpeg',
    );
  }
}

/// The photo picker; tests override it with a fake.
final Provider<PhotoPicker> photoPickerProvider = Provider<PhotoPicker>(
  (Ref ref) => const ChannelPhotoPicker(),
);
