import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import 'media_image.dart' show MediaPlaceholder;
import 'stash_picture.dart';

/// A performer shown under a card's title: the first one's picture sits
/// beside the title, and up to two names lead the line under it.
@immutable
class CardPerson {
  const CardPerson({required this.name, this.image});

  final String name;

  /// The performer's own picture (cropped to its top center in the
  /// circle); null shows their name on the neutral fill (D102.3).
  final ImageProvider<Object>? image;

  @override
  bool operator ==(Object other) =>
      other is CardPerson && other.name == name && other.image == image;

  @override
  int get hashCode => Object.hash(name, image);
}

/// The first performer's own picture, shrunk into a circle and cropped to
/// its top center, where the face is (D28.1); their name as plain text on
/// the neutral fill while it loads or when there is none (D102.3).
class CardAvatar extends StatelessWidget {
  const CardAvatar({super.key, required this.person});

  final CardPerson person;

  /// Initials of [name] (at most two letters): the first letters of the
  /// first two words ("Bea Cortland" -> "BC"); one word gives its first
  /// two letters ("Madonna" -> "MA"). Used for missing-picture circles
  /// under 64 dp (D131 Q1 A).
  static String initialsOf(String name) {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      return words.single.characters.take(2).toString().toUpperCase();
    }
    return words
        .take(2)
        .map((String w) => w.characters.first.toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    // D131 Q1 A: the 36 dp circle is under 64 dp, so a missing picture
    // shows initials (not the cut name). Fixed text scale + scale-down
    // so 200 % text never overflows; semantics carry the full name.
    final String initials = initialsOf(person.name);
    final Widget name = ClipOval(
      child: ColoredBox(
        // One neutral gray under every theme (D102.3, review r1 B2).
        color: p.placeholderFill,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space1),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  initials,
                  key: const ValueKey<String>('media-card-avatar-name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style:
                      (Theme.of(context).textTheme.labelMedium ??
                              const TextStyle())
                          .copyWith(
                            color: p.placeholderInk,
                            fontWeight: FontWeight.w600,
                            fontSize: StashTokens.cardAvatar * 0.4,
                          ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final ImageProvider<Object>? image = person.image;
    final ImageProvider<Object>? sized = image == null
        ? null
        : ResizeImage(image, width: (StashTokens.cardAvatar * dpr).round());
    // The full name stays in the outer row or card label (D131 Q1 A);
    // the circle itself stays excluded, like MediaPlaceholder.
    return ExcludeSemantics(
      child: SizedBox.square(
        key: const ValueKey<String>('media-card-avatar'),
        dimension: StashTokens.cardAvatar,
        child: image == null
            ? name
            : ClipOval(
                // StashPicture claims the picture (its download stops when
                // the card goes away first). Initials while it loads (as
                // before); once it failed or is gone, the breathing loading
                // fill, never the "no picture" initials (D150.1, r6 ruling).
                child: StashPicture(
                  image: sized!,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  frameBuilder: (
                    BuildContext c,
                    Widget img,
                    int? frame,
                    bool sync,
                  ) => sync || frame != null ? img : name,
                  failure: (BuildContext c) => const MediaPlaceholder(
                    key: ValueKey<String>('media-card-avatar-loading'),
                  ),
                ),
              ),
      ),
    );
  }
}
