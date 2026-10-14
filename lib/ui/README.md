# lib/ui — Stash Champ component library (P2.0)

Import everything with `import 'package:champ/ui/ui.dart';`.

Rules every component follows:
- Colors come from `StashPalette.of(context)` (theme extension in `app/theme/app_theme.dart`) and sizes/motion from `StashTokens`. No raw hex in `lib/ui` (checked by `test/ui/library_gates_test.dart`).
- All user-facing text is a parameter. Nothing is hard-coded.
- Images are passed in (`ImageProvider` or a builder). Components never fetch. Decode size is set from the laid-out box.
- Touch targets are at least 48 dp. Focus shows an accent ring outside the control. Durations drop to zero under reduced motion.
- Layout adapts to the space the component is given, never to the device type.

| Component | File | Mirrors (prototype / tablet mockup) |
|---|---|---|
| `StashPressable` (press, hover, focus, disabled, 48 dp target) | `foundation/pressable.dart` | `:active` scale + state layers in `prototype/css/components.css`, `--state-*` in `tokens.css` |
| `StashMotion` (reduced-motion durations) | `foundation/motion.dart` | `@media (prefers-reduced-motion)` blocks |
| `StashButton` (filled, tonal, outline, text, danger; small/regular/large; loading) | `buttons/stash_button.dart` | `.btn`, `.btn.primary`, `.btn.outline`, `.btn.ghost`, `.btn.danger`, `.btn.sm/.lg` |
| `StashIconButton` (toggle, badge count) | `buttons/stash_icon_button.dart` | `.iconbtn`, `.btn.icon` |
| `LikeButton` | `buttons/like_button.dart` | `.heart`, `.heart.pop` |
| `StashChip` (filter / removable) | `chips/stash_chip.dart` | `.chip`, `.chip.active`, `.chip .x` |
| `ContextChip` | `chips/stash_chip.dart` | tablet `.ribbon-strip .ctx-chip` |
| `CountPill`, `CountsRow` | `chips/stash_chip.dart` | `.mcount`, `.mcard .counts` (`screens-browse.css`) |
| `StashSegmented` | `chips/stash_segmented.dart` | `.segmented` |
| `MediaBadge`, `CounterBadge` | `badges/badges.dart` | `.badge`, tablet `.gcard .count-ov`; filter-count badge (tablet NOTES §3) |
| `RatingStars` (display / edit) | `rating/rating.dart` | `App.ui.stars` in `prototype/js/ui.js`, `.stars` |
| `MetadataRibbon` | `ribbon/metadata_ribbon.dart` | tablet `.ribbon`, `.rb-fill`, `.mcard.linked`; markers as chapter gaps (D26) |
| `RibbonStrip` | `ribbon/metadata_ribbon.dart` | tablet `.ribbon-strip`, `.rs-ctx`, `.ribbon-strip.linked` |
| `RibbonSeekBar` (player timeline) | `ribbon/ribbon_seek_bar.dart` | `.seek`, `.seek-thumb`, `.seek-tip` in `media.css`; markers as chapter gaps (D26) |
| `MediaImage`, `MediaPlaceholder`, `MediaDecodeSize` | `media/media_image.dart` | best fit with blurred sides (D28.5); one solid breathing placeholder (O-F9) |
| `StashMediaCard`, `CardPerson`, `CardLine`, `CardAvatar` (every kind) | `media/media_card.dart` | YouTube-style card, owner mockup `mockups/youtube-style/c-performer-picture.html` (D28.1): no box, 16:9 thumbnail, performer circle, title, one line |
| `SkeletonMediaCard` | `media/media_card.dart` | same geometry as the card, breathing (O-F9) |
| `MediaCardMetrics` (slot sizes, shelf widths) | `media/media_card_metrics.dart` | shelf cards 75% of a phone shelf, 40% of a wider one (D28.2) |
| `MediaGridLayout`, `mediaGridDelegate` | `media/media_grid.dart` | D28 grid table (ADAPTIVE-LAYOUT-SPEC §6): 1 per row on portrait phones, 2 on portrait tablets, nearest to 320 dp in landscape |
| `MediaListRow` | `media/media_list_row.dart` | `.listrow`, `.lr-thumb`, tablet list rows with ribbon |
| `SectionHeader` | `sections/section_header.dart` | `.row-head`, `.row-expand-btn`, `.carousel-head` |
| `ShelfRow`, `SeeMoreTile` | `sections/shelf_row.dart` | `.frow`, `.carousel-track`, `.see-more-tile`; tablet `.shelf-track` |
| `SkeletonBox`, `SkeletonLines`, `SkeletonRegion`, `BreathingFill`, `SkeletonBreath` | `states/skeleton.dart` | `.skel`, `.skel-line`; solid breathing fill in one shared phase (O-F9) |
| `StashSpinner` | `states/spinner.dart` | `.spinner` |
| `BufferingIndicator` | `states/buffering_indicator.dart` | YouTube-style delayed buffering ring on video (O-F25) |
| `StateBlock` (empty / error / offline, retry) | `states/state_block.dart` | `.state-block`; tablet `stateBlock()` |
| `OfflineBanner` | `states/state_block.dart` | `.netbanner`; tablet `offline()` |
| `StashToast`, `showStashToast`, `StashToastSlice` | `feedback/top_toast.dart`, `feedback/toast_slice.dart` | D177: the only toast, for every message. D162 "Raised companion": theme raised surface with an outline hairline, one face-slice pop, swipe or TalkBack dismiss, 2.8 s (5 s with an action; none with an action while TalkBack is on); `.banner` in `mockups/decisions/animated-toasts.html`. There is no white or plain look. |
| `AnchoredWindowHost`, `AnchoredWindowAnchor`, `AnchoredWindowFrame`, `AnchoredWindowRow`, `AnchoredWindowSection` | `windows/anchored_window.dart` | D58.10 / D60.3–5 anchored windows instead of bottom sheets (Reels Sort by / Filter, player settings) |

Where the prototype and the specs disagree, the specs win (DECISIONS.md precedence). Each deviation is noted in the component's doc comment.
