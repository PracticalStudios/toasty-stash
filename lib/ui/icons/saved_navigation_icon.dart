import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/prefs/app_preferences.dart';
import 'toast_icons.dart';

/// Saved actions use D159 artwork without changing their existing labels.
/// Both styles draw at [size], the size of the icon it replaces.
class SavedNavigationIcon extends ConsumerWidget {
  const SavedNavigationIcon({
    super.key,
    this.selected = false,
    this.size = 24,
    this.color,
    this.classicIcon = Icons.bookmark_outline_rounded,
  });
  final bool selected;
  final double size;
  final Color? color;
  final IconData classicIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(appPreferencesProvider.select((p) => p.toastIcons))
      ? ToastIcon(
          glyph: ToastGlyph.saved,
          selected: selected,
          size: size,
          color: color,
        )
      : Icon(classicIcon, size: size, color: color);
}
