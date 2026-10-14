// Pieces of the entity editor: jump chips, notices, footer and the pending
// image row; split out of entity_editor_screen.dart by job (B2-10).
part of 'entity_editor_screen.dart';

/// Section jump chips (prototype `.ed-jumps`).
class _JumpChips extends StatelessWidget {
  const _JumpChips({
    required this.sections,
    required this.active,
    required this.onJump,
  });

  final List<EditSection> sections;
  final EditSection? active;
  final ValueChanged<EditSection> onJump;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      label: l.editSectionsLabel,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.raised,
          border: Border(bottom: BorderSide(color: p.outlineVariant)),
        ),
        child: SingleChildScrollView(
          key: const ValueKey<String>('edit-jumps'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space3,
            vertical: StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              for (final EditSection s in sections)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: StashTokens.space2,
                  ),
                  child: StashChip(
                    key: ValueKey<String>('edit-jump-${s.name}'),
                    label: EditStrings.section(l, s),
                    selected: active == s,
                    onSelected: (_) => onJump(s),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A one-line notice with an action under the jump chips.
class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return ColoredBox(
      color: p.fill,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space2,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
            const SizedBox(width: StashTokens.space3),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextButton(
              key: const ValueKey<String>('edit-start-over'),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Footer (prototype `.ed-foot`): Delete on the start side, Save on the
/// end side.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.deleteLabel,
    required this.saveLabel,
    required this.saving,
    required this.savingLabel,
    required this.onDelete,
    required this.onSave,
  });

  final String? deleteLabel;
  final String saveLabel;
  final bool saving;
  final String savingLabel;
  final VoidCallback? onDelete;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        border: Border(top: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space3,
            vertical: StashTokens.space2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              if (deleteLabel != null)
                Flexible(
                  child: StashButton(
                    key: const ValueKey<String>('edit-delete'),
                    label: deleteLabel!,
                    icon: Icons.delete_outline_rounded,
                    variant: StashButtonVariant.danger,
                    onPressed: onDelete,
                  ),
                ),
              if (deleteLabel == null)
                const Spacer()
              else
                const SizedBox(width: StashTokens.space3),
              Flexible(
                child: StashButton(
                  key: const ValueKey<String>('edit-save'),
                  label: saveLabel,
                  loading: saving,
                  loadingSemanticLabel: savingLabel,
                  onPressed: onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A scraped image waiting for the next save (P3.4): its preview, where
/// it comes from (a remote image is downloaded by the server on save) and
/// Remove.
class _PendingImageRow extends ConsumerWidget {
  const _PendingImageRow({
    super.key,
    required this.slot,
    required this.url,
    required this.onRemove,
  });

  final String slot;
  final String url;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String label = switch (slot) {
      'cover_image' => l.scrapeImageCover,
      'front_image' => l.scrapeImageFront,
      'back_image' => l.scrapeImageBack,
      _ => l.scrapeImage,
    };
    final String? host = remoteImageHost(
      url,
      ref.watch(sessionImageLoaderProvider),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space4,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.fill,
          borderRadius: BorderRadius.circular(StashTokens.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.all(StashTokens.space3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ScrapedImage(
                url: url,
                width: 72,
                aspect: slot == 'image' ? 3 / 4 : 16 / 9,
                semanticLabel: label,
              ),
              const SizedBox(width: StashTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: t.labelLarge),
                    Text(
                      host == null
                          ? l.scrapeImagePending
                          : l.scrapeImageRemote(host),
                      style: t.bodySmall?.copyWith(color: p.textMuted),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        key: ValueKey<String>('edit-pending-remove-$slot'),
                        onPressed: onRemove,
                        child: Text(l.editRemove(label)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
