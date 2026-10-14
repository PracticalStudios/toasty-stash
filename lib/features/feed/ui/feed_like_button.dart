/// The like button outside the Feed (D36.6): the same heart and the same
/// per-server like as the Feed card's (`feedLikesProvider`). "Not for me"
/// stays in the Feed only.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../engine/feed_engine.dart';
import '../state/feed_likes.dart';

class SharedLikeButton extends ConsumerWidget {
  const SharedLikeButton({
    super.key,
    required this.post,
    this.size = StashTokens.iconSm,
    this.onMedia = false,
  });

  /// The item (its key decides the like; its studio, performers and tags
  /// feed the ranking).
  final FeedPost post;
  final double size;

  /// Drawn over video or images (a scrim pill behind the heart).
  final bool onMedia;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool liked = ref.watch(feedLikedProvider(post.key));
    return LikeButton(
      key: ValueKey<String>('like-${post.key}'),
      liked: liked,
      semanticLabel: l.feedLike,
      size: size,
      onMedia: onMedia,
      onChanged: (bool on) =>
          ref.read(feedLikesProvider.notifier).set(post, liked: on),
    );
  }
}
