# Changelog

All notable changes to Toasty Stash are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project intends to use [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- The For you Customize panel is tidier: shorter labels, no extra hint boxes, and the change count matches the editor.

## [1.0.0-beta.4] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's signing check changed.

## [1.0.0-beta.3] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's settings changed.

## [1.0.0-beta.2] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's signing checks changed.

## [1.0.0-beta.1] - 2026-10-15

This is a pre-release for testing ahead of 1.0.0. It is not the final release.

### Changed
- For you learns from your likes sooner: a like counts toward the next cards right away, a second taste is no longer crowded out, and "Less like this" takes a like back cleanly.
- The Reels filter's Add or search list shows the real picture for performers, studios, tags and groups when one exists.

### Fixed
- The Reels seek bar responds to touch again when the tab bar hides and in landscape.

## [1.0.0] - TBD

First public release.

### Added
- **For you**, a personalized feed ranked by your likes and viewing, shared across Home, Reels, and Feed.
- Home chip row built from your Stash web UI's saved front-page rows, plus a For you style mixer with plain-language weight sliders, presets, a learning-speed control, and a "pause learning" switch.
- A gallery shelf and recently added gallery/image rows inside For you, and a buildable Browse **hub** of modules (saved filters, recently added, continue watching, top rated, random picks, library stats, and more).
- **Reels:** full-screen vertical video, compact on-video info row, like pinned to the right edge, double-tap to like, volume control, and separate **Sort by** and **Filter** windows.
- **Feed:** scrollable feed of scenes and galleries with inline muted previews and full-screen playback with sound on tap; gallery posts open in Theater, the gallery page, or the image viewer (setting).
- **Mini player:** swipe the video down to dock it as a floating, resizable window that snaps to a corner and keeps playing while you browse.
- **Player:** YouTube-style watch page with an action row, chapter segments on the seek bar, **Up next** For you suggestions, swipe brightness/volume, and double-tap seek with +10 / −10 feedback.
- **Galleries:** theater and image viewer with an interactive segmented position line; tap a segment to jump, drag to scrub, with a floating position preview.
- YouTube-channel-style **performer, studio, and tag pages**, with a header, stats, favorite, and a chip row over an endless grid.
- **Find my server:** a local-network scan that can move a saved server to a new address.
- **Sort defaults:** gallery images sort by file name in natural order; each Browse list remembers its last sort with a Reset to default action.
- A "Random" sort with a **Reshuffle** button.
- One consistent card **⋮ menu** across Home, Browse, and Feed, including "More / Less like this".
- **Card previews:** hold a thumbnail to preview it; autoplay previews in single-column lists.
- A resume behavior setting (Ask / Always continue / Always start over), with Resume and Start over both offered on the scene page.
- A scene-detail and player flow that offers "Resume from mm:ss" and "Start from beginning".
- Settings for playback, Feed, Reels, appearance themes, and Data & storage cache controls.

### Changed
- New app logo and launcher icon (Play Gem with a gold crown).
- The player's Up next is endless For you suggestions; there is no queue.
- Landscape grids follow a width-based column rule; cards letterbox in the surface color.
- Back navigation unwinds in visible steps and never exits the app unintentionally, with no exit toast.
- Tapping the Home tab while already on Home jumps to the top without reloading.
- Settings were simplified; a Haptics switch was added and notifications stay off.
- The app no longer shows connectivity-lost banners or toasts; it shows cached content and refreshes quietly.
- Default skip is ±10 seconds.

### Removed
- Home top-bar avatar (server switching stays in Settings).
- The up-next/queue chip in the player action row.
- The end-of-video countdown popup.

[1.0.0]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0
[1.0.0-beta.4]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.4
[1.0.0-beta.3]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.3
[1.0.0-beta.2]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.2
[1.0.0-beta.1]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.1
