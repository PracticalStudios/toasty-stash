part of 'tag_picker.dart';

/// One tag row of the picker: a state box (tick / dash / removal / empty)
/// and the name. 48 dp minimum height, like the Browse option rows.
class _TagPickerRow extends StatelessWidget {
  const _TagPickerRow({
    super.key,
    required this.label,
    required this.box,
    required this.onTap,
    this.removalInk = false,
  });

  final String label;
  final _TagBox box;
  final VoidCallback onTap;
  final bool removalInk;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return StashPressable(
      onTap: onTap,
      semanticLabel: label,
      selected: box == _TagBox.check,
      pressScale: StashTokens.pressScaleRow,
      borderRadius: BorderRadius.zero,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space2,
        ),
        child: Row(
          children: <Widget>[
            _TagBoxIcon(box: box),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: removalInk ? p.dangerInk : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagBoxIcon extends StatelessWidget {
  const _TagBoxIcon({required this.box});

  final _TagBox box;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final (Color fill, IconData? icon, Color? ink, Color? border) =
        switch (box) {
          _TagBox.check => (p.action, Icons.check_rounded, p.onAction, null),
          // "Will be removed": the removal fill (D93 6 C owner note).
          _TagBox.remove => (p.danger, Icons.remove_rounded, p.onDanger, null),
          // "Some have it": a removal-coloured dash, readable in both
          // themes.
          _TagBox.dash => (
            Colors.transparent,
            Icons.remove_rounded,
            p.dangerInk,
            p.dangerInk,
          ),
          _TagBox.empty => (Colors.transparent, null, null, p.outline),
        };
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusSm),
        ),
        border: border == null
            ? null
            : Border.all(color: border, width: 1.5),
      ),
      child: icon == null ? null : Icon(icon, size: 16, color: ink),
    );
  }
}
