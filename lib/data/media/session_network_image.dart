part of 'session_images.dart';

/// Network image fetched through a [SessionImageLoader]. Equal by URL,
/// loader generation and freshness version (R03, R04), so the image
/// cache shares one decode per URL and size within a session, never across
/// sessions, and an invalidated image decodes again. [priority], [cancel]
/// and [want] only steer the download; they are not part of the key.
///
/// [want] is taken by the completer this provider creates (media rework
/// R1): that decode is then owned by the want and stops with the URL's
/// last want. Without a want (and without the step-1 [cancel] adapter) the
/// decode is pinned: it keeps its download alive until it settles.
@immutable
class SessionNetworkImage extends ImageProvider<SessionNetworkImage>
    implements
        ViewTrackedImage,
        WantedImage,
        WantCarryingImage,
        IdentifiedImage {
  const SessionNetworkImage(
    this.url,
    this.loader, {
    this.version = 0,
    this.priority = ImageFetchPriority.foreground,
    this.cancel,
    this.want,
  });

  final Uri url;
  final SessionImageLoader loader;
  final int version;
  final ImageFetchPriority priority;
  final ImageFetchCancel? cancel;
  final ImageWant? want;

  /// The same picture carrying [w] (its priority too).
  SessionNetworkImage withWant(ImageWant? w) => SessionNetworkImage(
    url,
    loader,
    version: version,
    priority: w?.priority ?? priority,
    want: w,
  );

  /// The picture alone: its URL, without the loader generation and
  /// freshness version the equality adds (D150.1).
  @override
  Object get pictureIdentity => url;

  /// The same picture with no want and no token: what long-lived stores
  /// (the decode memory) keep, so no released want is ever resolved again
  /// through them (R1 (1)).
  @override
  SessionNetworkImage get bare => want == null && cancel == null
      ? this
      : SessionNetworkImage(url, loader, version: version, priority: priority);

  @override
  Future<SessionNetworkImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<SessionNetworkImage>(this);

  /// Cancellations (and a closed loader) end quietly through an ephemeral
  /// error listener, which neither counts as a listener nor keeps the
  /// stream alive; any other error is rethrown there, so it is still
  /// reported (or handled by the image's own listener) as before (R3).
  @override
  ImageStreamCompleter loadImage(
    SessionNetworkImage key,
    ImageDecoderCallback decode,
  ) {
    final ImageStreamCompleter stream = MultiFrameImageStreamCompleter(
      codec: loadCodec(key, decode),
      scale: 1,
      debugLabel: key.url.path,
    );
    stream.addEphemeralErrorListener((Object error, StackTrace? _) {
      final MediaOutcome o = mediaOutcomeOf(error);
      if (o != MediaOutcome.cancelled && o != MediaOutcome.dead) throw error;
    });
    return stream;
  }

  /// Step-1 adapter for view claims: a provider that already carries a want
  /// (or a token) is not claimed again.
  @override
  void Function(ImageProvider<Object>? abandoned)? beginView() =>
      cancel != null || want != null ? null : loader.beginView(url);

  /// A display want for this picture whose [ImageViewClaim.attachTo] puts it
  /// on the provider the widget resolves (R1: the decode is owned, not
  /// pinned). Null when this provider already carries a want or a token.
  @override
  ImageViewClaim? beginClaim() => cancel != null || want != null
      ? null
      : _WantClaim(loader.want(url, priority: priority));

  /// Fetch and decode. Undecodable bytes are dropped from disk; when they
  /// came from disk the image is fetched once more from the server (a
  /// poisoned cache entry heals without a Retry). A file that still can't
  /// be decoded counts toward the URL's broken cap and fails with
  /// [ImageBroken]. O(B) for B encoded bytes plus the decode.
  @visibleForTesting
  static Future<ui.Codec> loadCodec(
    SessionNetworkImage key,
    ImageDecoderCallback decode, {
    ImageFetchCancel? cancel,
  }) async {
    final SessionImageLoader loader = key.loader;
    cancel ??= key.cancel;
    final ImageBytes first = await loader.fetchBytes(
      key.url,
      priority: key.priority,
      cancel: cancel,
      want: key.want,
    );
    try {
      final ui.Codec codec = await _decode(first.bytes, decode);
      loader._recordDecoded(key.url);
      return codec;
    } catch (_) {
      await loader.forget(key.url);
      if (!first.fromDisk) {
        loader._recordUndecodable(key.url, first.bytes);
        throw ImageBroken(key.url, BrokenReason.undecodable);
      }
    }
    final ImageBytes fresh = await loader.fetchBytes(
      key.url,
      priority: key.priority,
      cancel: cancel,
      want: key.want,
    );
    try {
      final ui.Codec codec = await _decode(fresh.bytes, decode);
      loader._recordDecoded(key.url);
      return codec;
    } catch (_) {
      await loader.forget(key.url);
      loader._recordUndecodable(key.url, fresh.bytes);
      throw ImageBroken(key.url, BrokenReason.undecodable);
    }
  }

  static Future<ui.Codec> _decode(
    Uint8List bytes,
    ImageDecoderCallback decode,
  ) async {
    if (bytes.isEmpty) throw StateError('empty image');
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is SessionNetworkImage &&
      other.url == url &&
      identical(other.loader, loader) &&
      other.version == version;

  @override
  int get hashCode => Object.hash(url, loader.generation, version);

  @override
  String toString() => 'SessionNetworkImage(${url.path})';
}

/// A view claim backed by an [ImageWant] (R1).
class _WantClaim implements ImageViewClaim {
  _WantClaim(this.want);

  final ImageWant want;

  @override
  ImageProvider<Object> attachTo(ImageProvider<Object> image) {
    if (image is ResizeImage) {
      final ImageProvider<Object> inner = image.imageProvider;
      final ImageProvider<Object> withWant = attachTo(inner);
      if (identical(withWant, inner)) return image;
      return ResizeImage(
        withWant,
        width: image.width,
        height: image.height,
        policy: image.policy,
        allowUpscaling: image.allowUpscaling,
      );
    }
    if (image is SessionNetworkImage &&
        image.url == want.url &&
        identical(image.loader, want._loader) &&
        image.cancel == null &&
        image.want == null) {
      return image.withWant(want);
    }
    return image;
  }

  @override
  void end(ImageProvider<Object>? abandoned) =>
      want.release(abandoned: abandoned);

  @override
  ValueListenable<int> get retrySignal => want.retrySignal;

  @override
  PictureFailure failure(Object error, ImageProvider<Object> key) {
    final SessionImageLoader loader = want._loader;
    switch (mediaOutcomeOf(error)) {
      case MediaOutcome.cancelled:
        return PictureFailure.cancelled;
      case MediaOutcome.dead:
        return PictureFailure.dead;
      case MediaOutcome.gone:
        loader.reportError(want.url, key);
        return PictureFailure.gone;
      case MediaOutcome.transient:
      case MediaOutcome.broken:
        if (loader.isClosed) return PictureFailure.dead;
        // An error the loader never saw (thrown while resolving, before any
        // request): no retry signal will come, the widget backs off itself.
        if (!loader.hasFailure(want.url)) {
          loader.reportError(want.url, key);
          return PictureFailure.retrySoon;
        }
        loader.reportError(want.url, key);
        return PictureFailure.retryLater;
    }
  }
}
