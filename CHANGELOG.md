# Changelog

All notable changes to Toasty Stash are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project intends to use [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0-beta.5] - 2026-10-17

Pre-release for testing ahead of 1.0.0.

### Changed
- The For you Customize panel is tidier: shorter labels, no extra hint boxes, and the change count matches the editor.
- Cleaner text: no long dashes, arrows or check symbols in labels and messages.
- The seek buttons read "Back 10 s" and "Forward 10 s", menu items that open a dialog lose the trailing dots, and screen readers say "by", "times" and "to" instead of reading symbols.

### Fixed
- On first launch, the app no longer flashes a black or white screen before it opens, and the server search no longer checks a port used only for testing.
- Switching servers no longer waits for the old server when it is slow to answer, and likes made on one server never show up or get saved on another.
- A like or a For you change made right after switching servers and back is no longer lost when an earlier save finishes late.
- The performer, tag and link pickers in the edit screens load more names as you scroll, so libraries with more than 40 can pick any of them.
- A server certificate's validity dates now show the year.
- Reopening a video that is playing in the mini window continues the same player instead of starting a second one, and Back or Next on a page stacked over the same video no longer leaves two videos playing.
- Rotating the phone in the Feed's two-column layout keeps the card at the top in place instead of jumping or losing it.
- Tapping a video that is already playing in the mini window, from a list or its own page, grows the mini window back instead of asking where to resume. Marker times and "Start from beginning" still jump to their time.
- On performer, studio, tag and group pages, switching between Videos, Galleries and the other chips fades the new list in and returns to where you were in it. A chip that joins the Home chip row fades in and grows to its width. A next page that fails to load is no longer requested over and over.
- The Reels picker lists Saved filters first, then Performers, Studios, Tags and Groups, and opens on Saved filters. When saved filters cannot be read, Retry and switching tabs no longer fail or leave the list loading.
- Likes, hides and For you changes made while the saved Feed state could not be read are kept on the device, so they survive closing the app and are applied once when the state can be read again.
- A proxy that asks for a client certificate no longer sends the setup back to the certificate screen over and over after the certificate was trusted; it now shows a connection error, since client certificates are not supported. Three connection messages are reworded.
- Gallery grid size: the cropped "By device" option is gone; the viewer Options sheet and Settings > Feed & Reels offer only 4, 6, 9 and 12, with the size in use selected when none was picked (6 on phones, 9 on tablets), and gallery images load in batches that follow that size.
- Reverse proxy setup: the first-run page points to More options, then Advanced, for servers behind a proxy; an address that redirects to HTTPS offers Switch to HTTPS; a 404 at a root address suggests adding the folder Stash runs in; a refused proxy sign-in says so and points to Advanced; a changed server certificate shows a Review certificate step and nothing is trusted until Trust is tapped; the image and live-update check runs on every setup.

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
[1.0.0-beta.5]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.5
[1.0.0-beta.4]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.4
[1.0.0-beta.3]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.3
[1.0.0-beta.2]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.2
[1.0.0-beta.1]: https://github.com/Unstable-Enjoyer/Toasty-Stash/releases/tag/v1.0.0-beta.1
