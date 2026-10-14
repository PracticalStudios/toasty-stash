import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/image_providers.dart';
import '../../../app/shell/window_class.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/media/session_images.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// D208 Q5 A: the gallery's performers beside the header cover. One
/// performer: picture plus name. Two or more: [face] dp round faces in at
/// most [phoneSlots] (phone) or [tabletSlots] (tablet) slots, fewer when
/// the column is narrow; the last slot becomes "+X" when there are more.
/// Every face is a 48 dp target (the hit area is padded around the face).
/// Missing pictures show initials (D131).
class GalleryHeaderPerformers extends ConsumerWidget {
  const GalleryHeaderPerformers({
    super.key,
    required this.performers,
    required this.onPerformer,
    required this.onMore,
  });

  final List<PerformerRef> performers;
  final ValueChanged<PerformerRef> onPerformer;

  /// "+X": opens the details panel at the full performer list.
  final VoidCallback onMore;

  /// Face diameter.
  static const double face = 36;
  static const int phoneSlots = 4;
  static const int tabletSlots = 5;

  /// Slot pitch: one 48 dp target per face, so targets never overlap.
  static const double pitch = StashTokens.minTouchTarget;

  /// Slots that fit [width] for a window of [window] size.
  static int slotsFor(Size window, double width) {
    final int most = window.shortestSide < WindowBreakpoints.medium
        ? phoneSlots
        : tabletSlots;
    final int fit = (width / pitch).floor();
    return math.max(1, math.min(most, fit));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (performers.isEmpty) return const SizedBox.shrink();
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    if (performers.length == 1) {
      return _single(context, images, performers.single);
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int slots = slotsFor(MediaQuery.sizeOf(context), box.maxWidth);
        final bool more = performers.length > slots;
        final int shown = more ? slots - 1 : performers.length;
        return Row(
          key: const ValueKey<String>('gallery-hero-performers'),
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < shown; i++)
              _faceButton(context, images, performers[i]),
            if (more) _moreButton(context, performers.length - shown),
          ],
        );
      },
    );
  }

  Widget _circle(SessionImageLoader? images, PerformerRef r) => SizedBox.square(
    dimension: face,
    child: ClipOval(
      child: MediaImage(
        image: images?.provider(r.imageUrl),
        placeholderSeed: 'performer-${r.id}',
        placeholderLabel: r.name,
        placeholderIsCircle: true,
      ),
    ),
  );

  Widget _faceButton(
    BuildContext context,
    SessionImageLoader? images,
    PerformerRef r,
  ) => StashPressable(
    key: ValueKey<String>('gallery-hero-performer-${r.id}'),
    onTap: () => onPerformer(r),
    semanticLabel: r.name,
    excludeSemantics: true,
    tooltip: r.name,
    borderRadius: const BorderRadius.all(Radius.circular(pitch / 2)),
    child: SizedBox.square(
      dimension: pitch,
      child: Center(child: _circle(images, r)),
    ),
  );

  Widget _moreButton(BuildContext context, int rest) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      key: const ValueKey<String>('gallery-hero-performers-more'),
      onTap: onMore,
      semanticLabel: '${l.sceneSectionPerformers}, ${l.entityMoreCount(rest)}',
      excludeSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(pitch / 2)),
      child: SizedBox.square(
        dimension: pitch,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(color: p.fill, shape: BoxShape.circle),
            child: SizedBox.square(
              dimension: face,
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l.sceneMoreTags(rest),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _single(
    BuildContext context,
    SessionImageLoader? images,
    PerformerRef r,
  ) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      key: ValueKey<String>('gallery-hero-performer-${r.id}'),
      onTap: () => onPerformer(r),
      semanticLabel: r.name,
      excludeSemantics: true,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: const BorderRadius.all(Radius.circular(pitch / 2)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: pitch),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: (pitch - face) / 2,
            end: StashTokens.space2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _circle(images, r),
              const SizedBox(width: StashTokens.space2),
              Flexible(
                child: Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
