import 'package:flutter/material.dart';

/// Semantic design tokens for Stash Champ ("Private Cinema Control Room", D8).
///
/// Single source of truth for every visual value: colors, spacing, radii,
/// motion, and type sizes live here — widgets and themes reference these
/// constants instead of embedding raw hex or pixel literals (DESIGN-SYSTEM
/// §6 token test). Values are seeded from DESIGN-SYSTEM.md §1–2 and the
/// flutter-design-audit baselines; derived hues document their reasoning.
abstract final class StashTokens {
  // Color roles (DESIGN-SYSTEM §1). The dark ladder is strictly increasing
  // in luminance: wall < surface < steel < card < raised.

  /// `bg/wall` — app background: the audit page tone `#1A242C` (graphite,
  /// inside DESIGN-SYSTEM's OLED-black..`#202B33` range). [textPrimary] on
  /// this wall measures ≈14.8:1; [accentAction] ≈6.5:1 (floor 5.2:1).
  static const Color wall = Color(0xFF1A242C);

  /// Accent presets of the customizer (prototype color sheet; E22):
  /// action accents for "Midnight", "Warm" and "Lavender", and the like
  /// accent that goes with "Lavender".
  static const Color accentMidnight = Color(0xFF4F9CF9);
  static const Color accentWarm = Color(0xFFE8925A);
  static const Color accentLavender = Color(0xFFD0BCFF);
  static const Color likeLavender = Color(0xFFEFB8C8);

  /// Behind the video frame (letterbox and "no player yet").
  static const Color playerBackground = Color(0xFF000000);

  /// Scrim behind sidecar caption text on the video (black @72%).
  static const Color captionScrim = Color(0xB8000000);

  /// Caption text size, inset from the video edge, and padding inside the
  /// caption scrim.
  static const double captionFontSize = 16;
  static const double captionInset = 8;
  static const EdgeInsets captionPadding = EdgeInsets.symmetric(
    horizontal: 6,
    vertical: 2,
  );

  /// Player screen (fork `PlaybackOverlay` / `PlaybackControls`): title
  /// and date sizes over the video, round control buttons (48 on phones,
  /// 56 on wide windows, 2 apart), the keyboard skip indicator (70 up from
  /// the bottom, its number size) with the 3 dp progress line, the seek
  /// preview frame (90 / 120 high, 1.5 border) and the bar thumb.
  static const double playerTitleFontSize = 24;
  static const double playerSubtitleFontSize = 16;
  static const double playerButtonWide = 56;
  static const double playerButtonGap = 2;
  static const double playerSkipIndicatorBottom = 70;
  static const double playerSkipIndicatorFontSize = 13;
  static const double playerSkipProgressHeight = 3;
  static const double playerPreviewHeight = 90;
  static const double playerPreviewHeightWide = 120;
  static const double playerPreviewBorder = 1.5;

  /// Line height of the seek preview's time label (`labelLarge`), before
  /// text scaling; the preview sits this plus [space1] above the bar.
  static const double playerPreviewLabelLine = 20;
  static const double playerPlaylistThumb = 120;

  /// Base content surface — one tonal step above [wall] for grouped lists
  /// and insets, derived inside the audit's graphite ladder.
  static const Color surface = Color(0xFF1F2A33);

  /// `surface/steel` — secondary panels (navigation shells, tool panels):
  /// projector gray with a slate-blue cast (hue ≈209°), sitting between
  /// [surface] and [card] on the ladder.
  static const Color steel = Color(0xFF24303A);

  /// `surface/card` — card tone, audit dark card `#2A3844`. On it
  /// [textPrimary] ≈11.3:1 and [textMuted] ≈6.9:1 — the DESIGN-SYSTEM floors.
  static const Color card = Color(0xFF2A3844);

  /// `surface/raised` — sheets, menus, dialogs. Deliberately lighter than
  /// [card]: in dark M3, elevation steps UP in tone so a sheet reads above
  /// the card it covers (audit §1 rule; `#374653` elevated baseline).
  static const Color raised = Color(0xFF374653);

  /// `accent/action` — primary action, focus ring, playback. Audit link
  /// blue `#48aff0` (hue ≈203°). On [wall] measures ≈6.0:1 (gates ≥3.0:1
  /// for graphic/large-text use).
  static const Color accentAction = Color(0xFF48AFF0);

  /// Pressed step of [accentAction] (theme mockup, Classic `pressed`).
  static const Color accentActionPressed = Color(0xFF2A8AD4);

  /// Classic bottom bar background: the wall tone at 96%
  /// (`rgba(26,36,44,.96)`).
  static const Color tabBarBackground = Color(0xF51A242C);

  // The values above and below are the Classic Stash palette. The default
  // theme was Natural Dark from D40 until D152 made it Toasty; every
  // theme's colors live in `theme_colors.dart` and reach widgets through
  // the theme. Feature code reads `StashPalette.of(context)`, never these
  // color constants.

  /// `text/link` — inline link text. Same hue family as [accentAction]
  /// per DESIGN-SYSTEM, held as its own token so the customizer can
  /// rewrite the action accent without silently moving link text.
  static const Color textLink = Color(0xFF48AFF0);

  /// `accent/like` — favorite/like only. Derived deep rose (hue ≈341°):
  /// a red-magenta pulled well off [danger]'s true red (hue 0°) so a like
  /// can never read as a failure state. Seeded from the audit rose baseline.
  static const Color like = Color(0xFFE0245E);

  /// `state/queued` — queued work and warnings. Derived amber (hue ≈30°),
  /// distinct from rose [like], red [danger], and green [success] so the
  /// four state hues never alias each other. Seeded from the audit warning
  /// baseline (DESIGN-SYSTEM anchor: amber).
  static const Color queued = Color(0xFFD9822B);

  /// `state/danger` — destructive actions and failures. Audit red
  /// `#db3737` (hue 0°).
  static const Color danger = Color(0xFFDB3737);

  /// `state/success` — completed jobs. Derived desaturated green
  /// (hue ≈137°, DESIGN-SYSTEM anchor: desaturated green): saturation held
  /// moderate so it sits calmly on graphite without competing with
  /// [accentAction]. Seeded from the audit success baseline.
  static const Color success = Color(0xFF2DA44E);

  /// `text/primary` — main copy. On [wall] measures ≈13.5:1.
  static const Color textPrimary = Color(0xFFF5F8FA);

  /// `text/muted` — secondary copy. On [card] measures ≈6.9:1
  /// (DESIGN-SYSTEM floor 6.9:1).
  static const Color textMuted = Color(0xFFBDCAD4);

  /// Content on solid accent fills — audit on-accent `#062231`. Dark ink
  /// on the light accent reaches ≈6.8:1; white would only reach ≈2.4:1.
  static const Color onAccent = Color(0xFF062231);

  /// Content on solid [danger] fills — white reaches ≈4.5:1 on `#DB3737`
  /// (audit contrast check).
  static const Color onDanger = Color(0xFFFFFFFF);

  /// Borders — audit white@15% composited over [wall] into an opaque tone.
  static const Color outline = Color(0xFF3C454C);

  /// Hairline separators — audit white@12% composited over [wall].
  static const Color outlineVariant = Color(0xFF363E45);

  /// Soft accent fill opacity (audit `accent-soft`: accent at 18%): soft
  /// containers and navigation selection indicators.
  static const double accentSoftOpacity = 0.18;

  /// Bottom-sheet drag handle geometry — 32×4 (audit sheet handle, which
  /// matches the M3 default; kept as a token so the size never gets
  /// hardcoded in a widget).
  static const Size sheetDragHandle = Size(32, 4);

  /// Spacing step 1 — 4 (DESIGN-SYSTEM §2 scale).
  static const double space1 = 4;

  /// Spacing step 2 — 8.
  static const double space2 = 8;

  /// Spacing step 3 — 12.
  static const double space3 = 12;

  /// Spacing step 4 — 16.
  static const double space4 = 16;

  /// Spacing step 5 — 24.
  static const double space5 = 24;

  /// Spacing step 6 — 32.
  static const double space6 = 32;

  /// The full spacing scale, ascending: 4/8/12/16/24/32 (DESIGN-SYSTEM §2).
  /// Tests pin these exact values.
  static const List<double> spacingScale = <double>[
    space1,
    space2,
    space3,
    space4,
    space5,
    space6,
  ];

  /// Small radius — chips, inputs, compact controls (DESIGN-SYSTEM §2:
  /// sm 6).
  static const double radiusSm = 6;

  /// Medium radius — buttons, list rows (DESIGN-SYSTEM §2: md 10).
  static const double radiusMd = 10;

  /// Large radius — cards, sheets, menus (DESIGN-SYSTEM §2: lg 16).
  static const double radiusLg = 16;

  /// Thumbnail corners of a media card (D28.1, mockup
  /// `c-performer-picture` `.thumb` radius 12).
  static const double radiusThumb = 12;

  /// Route push enter (INTERACTION-MOTION-SPEC §1 `dur/push`: 420 ms on
  /// the sheet curve, with parallax and dim).
  static const Duration durPush = Duration(milliseconds: 420);

  /// Route pop — mirrors the push (INTERACTION-MOTION-SPEC §1 `dur/pop`).
  static const Duration durPop = Duration(milliseconds: 400);

  /// Shell destination crossfade (INTERACTION-MOTION-SPEC §1 `dur/fade`:
  /// the 220 ms end of the 180/220 ms pair; destination switches crossfade
  /// and never slide).
  static const Duration durFade = Duration(milliseconds: 220);

  /// Fastest press feedback — lower bound of the 90–120 ms press window
  /// (INTERACTION-MOTION-SPEC §1 press row; DESIGN-SYSTEM §5).
  static const Duration durPressMin = Duration(milliseconds: 90);

  /// Default press feedback — upper bound of the 90–120 ms press window.
  static const Duration durPressMax = Duration(milliseconds: 120);

  /// Enter curve for every push, sheet-up, dialog, overlay, and expand
  /// (INTERACTION-MOTION-SPEC §1 `ease/sheet`).
  static const Cubic easeSheet = Cubic(0.32, 0.72, 0, 1);

  /// Exit curve for every pop, sheet-down, and dismiss
  /// (INTERACTION-MOTION-SPEC §1 `ease/out`).
  static const Cubic easeOut = Cubic(0.55, 0, 1, 0.45);

  // ---------------------------------------------------------------------
  // Component-library tokens (P2.0). Values mirror the owner's prototype
  // (`prototype/css/tokens.css`, `components.css`, `media.css`) wherever
  // they fit the DESIGN-SYSTEM scales; where the prototype and the spec
  // disagree the spec wins (DECISIONS precedence) and the comment says so.
  // Contrast figures are pinned by `test/ui/tokens_contrast_test.dart`.
  // ---------------------------------------------------------------------

  /// Tonal fill for chips, tonal buttons, count pills and inputs
  /// (prototype `--fill`). [textPrimary] on it ≈9.4:1; [textMuted] ≈6.0:1.
  static const Color fill = Color(0xFF354450);

  /// Stronger tonal fill — pressed tonal controls, selected segments
  /// (prototype `--fill-strong`).
  static const Color fillStrong = Color(0xFF3F4E5B);

  /// Hovered card tone (prototype `--card-hover`).
  static const Color cardHover = Color(0xFF33424E);

  /// Skeleton block tone (prototype `--skeleton`).
  static const Color skeleton = Color(0xFF33424E);

  /// Lighter step of a breathing placeholder (owner finding O-F9):
  /// white@6% laid over [skeleton] gives the second of the two close tones
  /// the placeholder eases between.
  static const Color skeletonHighlight = Color(0x0FFFFFFF);

  /// Neutral dark fill of a best-fitted thumbnail that has no image
  /// (D28.5; mockup `.thumb` background `#111`). Letterbox bars of a
  /// shown image take the surface colour instead (D51.4, `StashSurface`),
  /// except the playlist page's header cover, whose sides are this fill in
  /// every theme so the white icons over it read (D169).
  static const Color mediaBackdrop = Color(0xFF111111);

  /// Missing-image placeholder fill and ink (D102.3, owner rule: plain
  /// text on ONE neutral gray, no colours). Fixed pure grays — zero
  /// chroma, identical under every theme including custom warmth — so a
  /// tinted look (Navy, Classic) or a warm custom theme can never colour
  /// the placeholder. The fill reads as a tile on the dark grounds and on
  /// the light ones; [placeholderInk] on it measures ≈10:1. Both are
  /// theme-independent roles, like the media scrims: they do not live in
  /// [StashThemeColors] and are not moved by the customizer.
  static const Color placeholderFill = Color(0xFF333333);
  static const Color placeholderInk = Color(0xFFE8E8E8);

  /// Dark plate a studio logo sits on in a studio card (D114): the same in
  /// every theme, so a logo made for dark or light grounds reads alike.
  static const Color logoPlate = Color(0xFF1C1C1C);

  /// Light tile behind a studio logo on the image viewer's glass menu
  /// (D160 Q2 A): logos are drawn for light pages.
  static const Color viewerLogoTile = Color(0xFFE7E4DD);

  /// Splash charcoal (D137) and its cream ink: what the start gate paints
  /// until the saved theme has loaded. Theme-independent by design.
  static const Color splashCharcoal = Color(0xFF25211D);
  static const Color splashCream = Color(0xFFFFF5E8);

  /// Rating star fill (prototype `--star`) — also marker color 0.
  /// ≈7.4:1 on [card].
  static const Color star = Color(0xFFF5C518);

  /// Unlit rating star. The prototype's white@25% outline measures only
  /// ≈2.2:1 on [card]; this tone clears the 3:1 graphics floor (≈3.5:1 on
  /// [card], ≈4.5:1 on [wall]).
  static const Color starEmpty = Color(0xFF808B94);

  /// Danger-colored text and small icons on dark surfaces. [danger] itself
  /// only reaches ≈2.6:1 on [card], below the 4.5:1 text floor, so text
  /// uses this lighter member of the same red family (≈4.8:1 on [card],
  /// ≈6.3:1 on [wall]).
  static const Color dangerInk = Color(0xFFFF7B7B);

  /// Scrim behind text pills that sit on media (prototype
  /// `--pill-bg-strong`, black@60%). [textPrimary] on it stays ≥5.3:1 even
  /// over pure white media.
  static const Color mediaPill = Color(0x99000000);

  /// Ink for text and icons drawn straight on video or images (media
  /// cards, the player stage, Reels, the image viewer, Feed): a fixed
  /// white in every theme. Media looks the same whatever theme the app
  /// uses, and a light theme's dark text would vanish on a dark frame;
  /// the fixed scrims and shadows ([mediaScrim], [mediaShadow]) keep it
  /// readable over light frames too.
  static const Color mediaInk = Color(0xFFF1F1F1);

  /// Text shadow used for text drawn straight on media (prototype
  /// `text-shadow: 0 0 3px #000`).
  static const Color mediaShadow = Color(0xFF000000);

  /// Bottom gradient end behind captions on media (prototype black@75%).
  static const Color mediaScrim = Color(0xBF000000);

  /// Modal scrim (prototype `--overlay-scrim`, black@45%).
  static const Color overlayScrim = Color(0x73000000);

  /// Metadata ribbon track on media (tablet `.mcard .ribbon`, white@18%).
  static const Color ribbonTrack = Color(0x2EFFFFFF);

  /// Ribbon track while linked to a card (white@30%).
  static const Color ribbonTrackLinked = Color(0x4DFFFFFF);

  /// Player seek rail (prototype `--seek-rail`, white@28%).
  static const Color seekRail = Color(0x47FFFFFF);

  /// Player buffered range (prototype `--seek-buf`, white@45%).
  static const Color seekBuffered = Color(0x73FFFFFF);

  /// Action ink on the light top-toast surface (prototype
  /// `.toast .toast-action` `#0F6FAE`, ≈5.0:1 on [textPrimary]).
  static const Color inverseAction = Color(0xFF0F6FAE);

  /// Deterministic media placeholder gradient stops (prototype
  /// `App.ui.placeholder` PALETTE; DESIGN-SYSTEM §7 seeded placeholders).
  static const List<Color> placeholderPalette = <Color>[
    Color(0xFF3D5A73),
    Color(0xFF5C4A75),
    Color(0xFF75503D),
    Color(0xFF3D7560),
    Color(0xFF753D5C),
    Color(0xFF4A5D75),
    Color(0xFF6B705C),
    Color(0xFF756B3D),
    Color(0xFF3D6B75),
    Color(0xFF5E3D75),
  ];

  /// State-layer ink opacity while hovered (prototype `--state-hover`).
  static const double stateHoverOpacity = 0.08;

  /// State-layer ink opacity while focused (prototype `--state-focus`).
  static const double stateFocusOpacity = 0.10;

  /// State-layer ink opacity while pressed (prototype `--state-press`).
  static const double statePressOpacity = 0.12;

  /// Opacity of disabled controls (prototype `.btn:disabled`).
  static const double disabledOpacity = 0.45;

  /// Opacity of the illustration glyph in empty/error blocks (prototype
  /// `.state-block svg` opacity .5).
  static const double stateIconOpacity = 0.5;

  /// Placeholder initials opacity (prototype placeholder text white@22%).
  static const double placeholderLabelOpacity = 0.22;

  /// Minimum touch target for every interactive control
  /// (ACCESSIBILITY-LOCALIZATION §1: ≥48 dp on Android).
  static const double minTouchTarget = 48;

  /// Focus ring stroke (visible keyboard ring, DESIGN-SYSTEM §5).
  static const double focusRingWidth = 2;

  /// Distance from a control's edge to the outside of its focus ring
  /// (ring width plus an equal gap), so a focus ring never reads as the
  /// inset selection outline.
  static const double focusRingOffset = 4;

  /// Selection mark (check circle) on cards in selection mode (prototype
  /// `.selectbox` 20 + 2 border).
  static const double selectionMark = 22;

  /// Blur of the shadow under text drawn straight on media. Stash web UI
  /// `text-shadow: 0 0 3px #000`: a CSS blur of 3px is a Gaussian sigma of
  /// 1.5, and Flutter maps blurRadius r to sigma 0.57735 * r + 0.5, so
  /// r = 1.732 gives the same softness.
  static const double mediaShadowBlur = 1.732;

  /// Opacity of the studio name drawn on a thumbnail (prototype
  /// `.studio-ov` opacity .75).
  static const double mediaLabelOpacity = 0.75;

  /// Widest share of a thumbnail's width the studio overlay may take
  /// (Stash web UI `.studio-overlay` max-width 40%).
  static const double overlayMaxFraction = 0.40;

  // ---- Text on thumbnails, mirrored from the Stash v0.31.1 web UI ----
  // The web UI sets `html { font-size: 14px }`, so 1rem = 14 px there.
  // Sources: GridCard/styles.scss (.studio-overlay), Scenes/styles.scss
  // (.scene-specs-overlay, .scene-interactive-speed-overlay,
  // .overlay-resolution). No rating banner: cards show no rating (D20).

  /// 1rem in the web UI.
  static const double webRem = 14;

  /// Corner offset of thumbnail text (0.7rem).
  static const double mediaOverlayInset = 0.7 * webRem;

  /// Bottom offset of the specs and interactive-speed text (1rem).
  static const double mediaOverlayBottom = 1 * webRem;

  /// Gap between resolution and duration (`margin-right: 0.3rem`).
  static const double mediaOverlayGap = 0.3 * webRem;

  /// Letter spacing of thumbnail text (-0.03rem).
  static const double mediaOverlayLetterSpacing = -0.03 * webRem;

  /// Font size of thumbnail text (inherits 1rem).
  static const double mediaOverlayFontSize = webRem;

  /// Studio logo height on a thumbnail (`.studio-overlay .image-thumbnail`).
  static const double mediaStudioLogoHeight = 50;

  /// The specs overlay fades out on hover (`transition: opacity 0.5s`).
  static const Duration mediaSpecsHoverFade = Duration(milliseconds: 500);

  /// Accent edge on a linked ribbon strip (tablet `.ribbon-strip.linked`).
  static const double linkedEdge = 3;

  /// Glow blur on a linked ribbon fill (tablet `.mcard.linked`).
  static const double ribbonGlowBlur = 8;

  /// Inline icon size for badges, chips and count pills.
  static const double iconXs = 16;

  /// Small icon (DESIGN-SYSTEM §7: 20 dp grid).
  static const double iconSm = 20;

  /// Standard icon (DESIGN-SYSTEM §7: 24 dp grid).
  static const double iconMd = 24;

  /// Empty/error state illustration icon (prototype `.state-block svg`).
  static const double iconState = 44;

  /// Small button visual height (prototype `.btn.sm`).
  static const double buttonHeightSm = 36;

  /// Default button visual height (prototype `.btn`).
  static const double buttonHeight = 40;

  /// Large button visual height (prototype `.btn.lg`).
  static const double buttonHeightLg = 48;

  /// Chip visual height (prototype `.chip`).
  static const double chipHeight = 32;

  /// Compact chip / context-chip visual height (prototype `.chip.sm`).
  static const double chipHeightSm = 24;

  /// Media badge height (prototype `.badge`).
  static const double badgeHeight = 20;

  /// Ribbon thickness on Feed media (tablet NOTES: 3 px).
  static const double ribbonFeed = 3;

  /// Ribbon thickness on a card thumbnail (tablet `.mcard .ribbon`).
  static const double ribbonCard = 4;

  /// Ribbon thickness inside a detail context strip (`.ribbon-strip`).
  static const double ribbonStrip = 5;

  /// Ribbon thickness while linked (`.mcard.linked`).
  static const double ribbonLinked = 6;

  /// Transparent gap splitting a ribbon into chapter segments at each
  /// marker (D26, owner finding O-F2: YouTube-style segments, never dots
  /// or ticks).
  static const double ribbonMarkerGap = 2;

  /// Seek track thickness at rest (prototype `.seek-track`).
  static const double seekTrack = 4;

  /// Seek track thickness while scrubbing (prototype `.seek.dragging`).
  static const double seekTrackActive = 8;

  /// Seek thumb diameter (prototype `.seek-thumb`).
  static const double seekThumb = 14;

  /// Transparent gap splitting the seek bar into chapter segments at each
  /// marker (D26, O-F2).
  static const double seekMarkerGap = 3;

  /// Extra height of the segment under the thumb while scrubbing (D26).
  static const double seekSegmentGrow = 3;

  /// Shelf card width as a share of the shelf's width (D28.2): shelves
  /// under 600 dp wide (phones) show one card and the start of the next;
  /// wider shelves (tablets, landscape phones) about two and a half.
  static const double shelfCardFractionCompact = 0.75;
  static const double shelfCardFractionWide = 0.40;

  /// List-row thumbnail width below 600 dp of row width (prototype
  /// `.lr-thumb` 64×36).
  static const double listThumbCompact = 64;

  /// List-row thumbnail width from 600 dp of row width (tablet list rows
  /// 96×54).
  static const double listThumbWide = 96;

  /// Content width from which gutters widen (tablet NOTES: "under 720
  /// … gutters 16").
  static const double roomyContentWidth = 720;

  /// Side gutter below [roomyContentWidth] (prototype `--gutter`).
  static const double gutterCompact = space4;

  /// Side gutter from [roomyContentWidth] (tablet `--gutter`).
  static const double gutterRoomy = space5;

  /// The side gutter for a content [width]: [gutterCompact] below
  /// [roomyContentWidth], [gutterRoomy] from it.
  static double contentGutter(double width) =>
      width < roomyContentWidth ? gutterCompact : gutterRoomy;

  /// Gap between cards in shelves and grids (tablet `.shelf-track` 12;
  /// the prototype's 10 is off the spacing scale).
  static const double cardGap = space3;

  // ---- D28.2 / D28.5 grid: one 16:9 card for every kind ----
  // Table: ADAPTIVE-LAYOUT-SPEC §6 "D28 grid table". No size options.

  /// Grid columns in a portrait window whose shorter side is under 600 dp
  /// (portrait phones), for every kind.
  static const int gridColumnsPhonePortrait = 1;

  /// Grid columns in a portrait window whose shorter side is 600 dp or
  /// more (portrait tablets), for every kind.
  static const int gridColumnsTabletPortrait = 2;

  /// Grid columns in a landscape window whose shorter side is under
  /// 600 dp (landscape phones), at most, for every kind (D46, YouTube).
  static const int gridColumnsPhoneLandscape = 2;

  /// Landscape windows: narrowest card. The columns are as many cards of
  /// at least this width as fit (D46, like YouTube's grid: 3 per row on a
  /// 12.4" tablet at about 1200–1450 dp, 4 from about 1560 dp, 5 from
  /// about 1950 dp).
  static const double gridMinCardWidth = 380;

  /// Space between grid rows: from the text block under one card to the
  /// next thumbnail (O-F20, YouTube rhythm 12–16; was 24). Equal to
  /// [cardMetaGap] (thumbnail to its text), so the spacing reads the same
  /// above and below a card's text in Home and Browse lists and grids.
  static const double gridRowGap = space3;

  /// Space between Feed cards (Feed keeps its own, roomier rhythm: each
  /// card has a header row above its media; not part of O-F20).
  static const double feedCardGap = space5;

  // ---- Card anatomy under the thumbnail (D28.1) ----

  /// First performer's picture beside the title (mockup `.av` 36).
  static const double cardAvatar = 36;

  /// Space between the thumbnail and the text under it, and between the
  /// performer picture and the title.
  static const double cardMetaGap = space3;

  /// Space between the title and the line under it.
  static const double cardLineGap = space1;

  /// Space between the parts of the line under the title (names, "+N",
  /// sorted-by value).
  static const double cardLinePartGap = space2;

  // ---- Best-fit media (D28.5) ----

  /// Landscape media aspect: every media card frame (D28.5), scene and
  /// gallery heroes.
  static const double aspectLandscape = 16 / 9;

  /// Portrait media aspect (performer and group heroes, 3:4).
  static const double aspectPortrait = 3 / 4;

  /// Readable width cap for state blocks and banners (ADAPTIVE-LAYOUT-SPEC
  /// §3 readable-width rule; tablet mockup centered card 560).
  static const double readableMaxWidth = 560;

  /// Browse hub tile grid (prototype `.hub-tiles`: equal columns, gap 10;
  /// owner finding O-F1).
  static const double hubTileGap = 10;

  /// Hub tile padding: top 14, sides 6, bottom 12 (prototype
  /// `.hub-tiles .tile`).
  static const EdgeInsets hubTilePadding = EdgeInsets.fromLTRB(6, 14, 6, 12);

  /// Hub tile icon size, and the gap between icon, label and count.
  static const double hubTileIcon = 26;
  static const double hubTileInnerGap = 4;

  /// Narrowest tile that still allows all eight hub tiles in one row on an
  /// expanded window; otherwise the hub uses four columns.
  static const double hubTileMinWidthOneRow = 104;

  /// Least height of a hub stat tile (prototype `.hub-saved`: 52).
  static const double hubSavedMinHeight = 52;

  /// Section heading above hub groups (prototype `.section-heading`:
  /// padding 16 top, 8 bottom).
  static const double sectionHeadingTop = space4;
  static const double sectionHeadingBottom = space2;

  /// Press scale for buttons and chips (INTERACTION-MOTION-SPEC §1:
  /// 0.96–0.985).
  static const double pressScale = 0.96;

  /// Press scale for cards and tiles (prototype `.mcard:active` 0.97).
  static const double pressScaleCard = 0.97;

  /// Press scale for full-width rows (prototype settings rows 0.985).
  static const double pressScaleRow = 0.985;

  /// Heart/like pop peak scale (MOTION-SPEC §4 Feed 1→1.25→1).
  static const double likePopScale = 1.25;

  /// Seek thumb scale while scrubbing (prototype `.seek.dragging`).
  static const double seekThumbActiveScale = 1.35;

  /// Press-release spring (MOTION-SPEC §1 `--spring`, ~10–15% overshoot).
  static const Cubic springPop = Cubic(0.34, 1.4, 0.64, 1);

  /// Color/state change curve (MOTION-SPEC §1 `--ease-emphasized`).
  static const Cubic easeEmphasized = Cubic(0.2, 0, 0, 1);

  /// Spring release after a press (MOTION-SPEC §1: 160–200 ms).
  static const Duration durPressRelease = Duration(milliseconds: 180);

  /// Spring release of hub tiles and the saved-filters row (prototype
  /// `.tile` / `.hub-saved` transition 260 ms; owner finding O-F1).
  static const Duration durPressReleaseTile = Duration(milliseconds: 260);

  /// Color/state changes such as selection fills (MOTION-SPEC §4 Browse
  /// chip bg/color 240 ms, emphasized curve).
  static const Duration durState = Duration(milliseconds: 240);

  /// Small pops and bubbles: seek thumb, time bubble (MOTION-SPEC §4
  /// Player 160 ms).
  static const Duration durMicro = Duration(milliseconds: 160);

  /// Heart/like pop (MOTION-SPEC §4 Feed reactions 200 ms spring).
  static const Duration durLikePop = Duration(milliseconds: 200);

  /// Thumbnail-to-image crossfade (MOTION-SPEC §4 full-res swap 260 ms).
  static const Duration durImageFade = Duration(milliseconds: 260);

  /// Theater open (MOTION-SPEC §4 "Theater enter … 380 ms sheet"): the
  /// gallery theater grows out of its card on the sheet curve.
  static const Duration durTheaterOpen = Duration(milliseconds: 380);

  /// Feed video → fullscreen (owner pick D83.1 B, "near-instant, one
  /// piece"): the fullscreen page fades and scales in from the card.
  static const Duration durOpenFullscreen = Duration(milliseconds: 100);

  /// Card → watch page (owner pick D83.3 C, "sliding door"): the whole
  /// page slides up as one panel.
  static const Duration durOpenPage = Duration(milliseconds: 160);

  /// Longest wall time of such an open on a slow device (review r2 N5):
  /// the motion is then cut short.
  static const Duration durOpenMaxWall = Duration(milliseconds: 500);

  /// Theater close (MOTION-SPEC §4 shared close, 240 ms exit curve): the
  /// gallery theater shrinks back into its card.
  static const Duration durTheaterClose = Duration(milliseconds: 240);

  /// Start scale of a theater opened with no card to grow from
  /// (MOTION-SPEC §4 theater enter 0.96 → 1).
  static const double theaterEnterScale = 0.96;

  /// End scale of such a theater when it closes (shared close 0.97).
  static const double theaterExitScale = 0.97;

  /// Share of the theater open over which its content fades in on top of
  /// the card it grows from (0–1 of the open).
  static const double theaterContentFade = 0.5;

  /// Gallery theater slideshow: the next page crossfades over the last
  /// one on the sheet curve (owner finding O-F11).
  static const Duration durSlideshowFade = Duration(milliseconds: 400);

  /// Chevron rotation on an expandable row head (MOTION-SPEC §4 Home).
  static const Duration durChevron = Duration(milliseconds: 320);

  /// Warning strip at the top grows in (D91 P3: emphasized curve) and
  /// shrinks away (200 ms exit curve); the page slides with it.
  static const Duration durStripIn = Duration(milliseconds: 240);
  static const Duration durStripOut = Duration(milliseconds: 200);

  /// Accordion rows open (340 ms sheet curve) and close (200 ms exit
  /// curve), D91 P4 ("Web UI only").
  static const Duration durAccordionOpen = Duration(milliseconds: 340);
  static const Duration durAccordionClose = Duration(milliseconds: 200);

  /// Pane / tab content change: the old content fades out over the new
  /// one (D91 P7).
  static const Duration durPaneFade = Duration(milliseconds: 150);

  /// Toast banner enter (MOTION-SPEC §3: 400 ms sheet curve).
  static const Duration durToastIn = Duration(milliseconds: 400);

  /// Toast banner exit (MOTION-SPEC §3: 240 ms exit curve).
  static const Duration durToastOut = Duration(milliseconds: 240);

  /// Toast auto-dismiss without an action (MOTION-SPEC §3: ~2.8 s).
  static const Duration toastDwell = Duration(milliseconds: 2800);

  /// Toast auto-dismiss with an action (MOTION-SPEC §3: 5 s).
  static const Duration toastDwellAction = Duration(seconds: 5);

  /// Toast enter travel (MOTION-SPEC §3: slides down from −20 px).
  static const double toastTravelIn = 20;

  /// Toast exit travel (MOTION-SPEC §3: slides up 24 px).
  static const double toastTravelOut = 24;

  /// One breath of a loading placeholder (owner finding O-F9): from the
  /// skeleton tone to its lighter step and back, ease-in-out, repeating.
  /// Every placeholder on screen breathes in the same phase.
  static const Duration durBreath = Duration(milliseconds: 1800);

  /// D172 Q1 C: a placeholder stays still this long after it appears;
  /// it starts breathing only if the wait goes on (most loads end first).
  static const Duration durBreathDelay = Duration(milliseconds: 1000);

  /// D172 Q1 C: once [durBreathDelay] has passed, the breath grows in
  /// over this long (no jump into the shared phase).
  static const Duration durBreathRamp = Duration(milliseconds: 900);

  // ---------------------------------------------- loading rules (D172)

  /// D172 Q4 C: a loading spinner appears only once the wait has lasted
  /// this long (the video ring's 300 ms rule, app-wide) ...
  static const Duration durSpinnerDelay = Duration(milliseconds: 300);

  /// ... and once shown it stays at least this long, so it never flashes.
  static const Duration durSpinnerMin = Duration(milliseconds: 500);

  /// D172 Q2 B: the visible row waits at most this long after its data
  /// for its pictures, then appears as a unit with what is ready.
  static const Duration durRevealCap = Duration(milliseconds: 500);

  /// Spinner revolution — linear and infinite (prototype `.spinner`).
  static const Duration durSpinner = Duration(milliseconds: 800);

  /// Hard ceiling for any finite animation (MOTION-SPEC §1).
  static const Duration durCeiling = Duration(milliseconds: 500);

  // --------------------------------------------- buffering (O-F25, D38)

  /// A video that starts within this long never shows a loading
  /// indicator (YouTube-style delayed buffering ring).
  static const Duration durBufferingDelay = Duration(milliseconds: 300);

  /// The buffering ring fades in on the sheet curve ...
  static const Duration durBufferingIn = Duration(milliseconds: 200);

  /// ... and out on the exit curve as playback takes over.
  static const Duration durBufferingOut = Duration(milliseconds: 160);

  /// One head-and-tail sweep of the buffering ring (Material indeterminate
  /// period); the ring keeps turning across sweeps.
  static const Duration durBufferingSweep = Duration(milliseconds: 1333);

  /// Buffering ring on a full-screen video (player, Reels, viewer clips).
  static const double bufferingSize = 40;
  static const double bufferingStroke = 3;

  /// Buffering ring on an inline preview (Feed card).
  static const double bufferingSizeInline = 30;
  static const double bufferingStrokeInline = 2.5;

  /// Poster crossfade into the first video frame.
  static const Duration durPosterFade = Duration(milliseconds: 220);

  // ----------------------------------------------- Feed inline video (O-F27)

  /// Round play / pause in the middle of an inline preview's controls.
  static const double inlinePlayButton = 52;

  /// Visual circle of an inline media button (48 dp touch target).
  static const double inlineButtonVisual = 32;

  /// Inline controls hide after this long while playing (the shared
  /// [controlsHide], D168.2 Q1 A).
  static const Duration inlineControlsHide = controlsHide;

  // ------------------------------- video controls: watch page and Feed (D168)

  /// D167 / D168.2: the one controls animation the Home watch page and the
  /// Feed share, YouTube regular-player style: the whole controls layer
  /// (on the watch page the three centre buttons too; in the Feed the
  /// centre circle and the card's controls) fades in and out this fast.
  /// Read it through `StashMotion.controls` (reduced motion: instant).
  static const Duration durControlsFade = Duration(milliseconds: 100);

  /// D168.2 Q1 A: while playing, the controls hide this long after the
  /// last touch, on the watch page and in the Feed. Q2 A: while paused
  /// they stay until the next tap (no timer).
  static const Duration controlsHide = Duration(seconds: 3);

  // --------------------------------------------- gallery theater (O-F26)

  /// The theater's ground: a clean near-black center easing into black
  /// at the edges (a soft vignette; no images behind the grid).
  static const Color theaterVignetteCenter = Color(0xFF0C0F12);
  static const Color theaterVignetteEdge = Color(0xFF000000);

  // ------------------------------------- gallery page justified rows (O-F29)

  /// Target row height: portrait phones, and tablets or landscape.
  static const double justifiedRowPhone = 156;
  static const double justifiedRowWide = 220;

  /// Gap between images, across and between rows.
  static const double justifiedGap = 3;

  /// Aspect ratios used for the layout are clamped to this range.
  static const double justifiedMinAspect = 0.5;
  static const double justifiedMaxAspect = 3;

  /// Type scale (DESIGN-SYSTEM §2 — sizes live in tokens). Sizes follow the
  /// audit's Major-Second ladder: display 57/45/36, headline 32/28/24,
  /// title 22/16/14, body 16/14/12, label 14/12/11. Body and labelMedium
  /// are weight 400; titleMedium/titleSmall and labelLarge/labelSmall are
  /// 500 (audit: label+title small 500, buttons 500–600); titleLarge is
  /// 600 (screen titles per the audit checklist). Display and headline
  /// keep the framework weight because the audit specifies none. Every
  /// style paints [textPrimary]; the display face itself is wired when the
  /// bundled font assets land (DESIGN-SYSTEM §2).
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 57, color: textPrimary),
    displayMedium: TextStyle(fontSize: 45, color: textPrimary),
    displaySmall: TextStyle(fontSize: 36, color: textPrimary),
    headlineLarge: TextStyle(fontSize: 32, color: textPrimary),
    headlineMedium: TextStyle(fontSize: 28, color: textPrimary),
    headlineSmall: TextStyle(fontSize: 24, color: textPrimary),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
  );
}
